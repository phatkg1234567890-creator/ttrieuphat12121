/**
 * PoseIsland Boss Hop API Server (Zero-dependency Node.js)
 * - Lưu thông tin PoseIsland / thời gian boss từ các account gửi lên
 * - Tự động tính thời gian còn lại theo real-time
 * - Gán server sắp ra boss cho các account khi gọi /api/assign
 *
 * Chạy: node api_server.js
 * Biến môi trường tùy chọn:
 *   PORT=3000
 *   API_KEY=your_secret_key (để trống nếu không cần auth)
 *   MAX_ASSIGN_PER_SERVER=4 (số account tối đa được gán vào cùng 1 server)
 */

const http = require("http");
const fs = require("fs");
const path = require("path");
const { URL } = require("url");

const PORT = Number(process.env.PORT || 3000);
const API_KEY = process.env.API_KEY || "";
const MAX_ASSIGN_PER_SERVER = Number(process.env.MAX_ASSIGN_PER_SERVER || 12);
const DB_FILE = path.join(__dirname, "servers_db.json");

const SERVER_EXPIRE_MS = 60 * 60 * 1000; // Xóa server nếu quá 60 phút không có cập nhật
const STALE_ZERO_EXPIRE_MS = 6 * 60 * 1000; // Tự xóa server đã về 0s quá 6 phút (qua lượt boss + 5p rương)
const SPAWN_WINDOW_MS = 5 * 60 * 1000;      // Trong vòng 5 phút sau giờ boss ra vẫn cho phép TP vào bình thường
const ASSIGN_TTL_MS = 90 * 1000;        // Thời gian giữ slot gán cho 1 account (90s)
const CHEST_DURATION_MS = 4 * 60 * 1000; // Sau khi boss chết, ưu tiên nhặt rương trong 4 phút
const FOUND_CHEST_DURATION_MS = 90 * 1000; // Rương tình cờ quét thấy: chỉ ước lượng còn 90s
const MIN_CHEST_ASSIGN_SEC = 20;         // Chỉ gán server rương nếu còn >= 20s để kịp vào nhặt
const FULL_COOLDOWN_MS = 30 * 1000;      // Tạm bỏ qua server báo đầy trong 30s

/** @type {Map<string, any>} */
const servers = new Map();
let dbDirty = false;
let apiAssignUnlocked = false;
let hydraApiAssignUnlocked = false;

function loadDb() {
	try {
		if (!fs.existsSync(DB_FILE)) return;
		const raw = fs.readFileSync(DB_FILE, "utf8");
		const parsed = JSON.parse(raw);
		if (Array.isArray(parsed)) {
			const now = Date.now();
			for (const srv of parsed) {
				if (srv && srv.jobId && now - (srv.updatedAt || 0) < SERVER_EXPIRE_MS) {
					servers.set(srv.jobId, srv);
				}
			}
			console.log(`[DB] Loaded ${servers.size} active servers.`);
		}
	} catch (err) {
		console.error("[DB] Load error:", err.message);
	}
}

function saveDbIfDirty() {
	if (!dbDirty) return;
	dbDirty = false;
	try {
		const list = Array.from(servers.values());
		fs.writeFileSync(DB_FILE, JSON.stringify(list, null, 2), "utf8");
	} catch (err) {
		console.error("[DB] Save error:", err.message);
	}
}

function cleanupServers() {
	const now = Date.now();
	let changed = false;
	for (const [jobId, srv] of servers.entries()) {
		// Xóa server quá cũ
		if (now - srv.updatedAt > SERVER_EXPIRE_MS) {
			servers.delete(jobId);
			changed = true;
			continue;
		}
		const chestActive = Boolean(srv.chestExpiresAt && srv.chestExpiresAt > now);
		const remSec = getRemainingSec(srv, now);
		if (
			!srv.bossAlive &&
			!chestActive &&
			remSec === 0 &&
			now - (srv.estimatedSpawnAt || srv.updatedAt || 0) > STALE_ZERO_EXPIRE_MS
		) {
			servers.delete(jobId);
			changed = true;
			continue;
		}
		// Dọn các assignment hết hạn
		if (srv.assignments) {
			for (const [acc, exp] of Object.entries(srv.assignments)) {
				if (exp <= now) {
					delete srv.assignments[acc];
					changed = true;
				}
			}
		}
		if (srv.lootedBy) {
			for (const [acc, exp] of Object.entries(srv.lootedBy)) {
				if (exp <= now) {
					delete srv.lootedBy[acc];
					changed = true;
				}
			}
		}
	}
	if (changed) dbDirty = true;
}

function getRemainingSec(srv, now = Date.now()) {
	if (srv.bossAlive) return 0;
	if (typeof srv.estimatedSpawnAt === "number") {
		return Math.max(0, Math.ceil((srv.estimatedSpawnAt - now) / 1000));
	}
	return null;
}

function getChestRemainingSec(srv, now = Date.now()) {
	if (srv.bossAlive) return 0;
	const explicitSec =
		srv.chestExpiresAt && srv.chestExpiresAt > now
			? Math.ceil((srv.chestExpiresAt - now) / 1000)
			: 0;
	const isDeadCycle = Boolean(srv.deadCycleUntil && srv.deadCycleUntil > now);
	let spawnWindowSec = 0;
	if (
		!isDeadCycle &&
		typeof srv.estimatedSpawnAt === "number" &&
		now >= srv.estimatedSpawnAt &&
		now - srv.estimatedSpawnAt <= SPAWN_WINDOW_MS
	) {
		spawnWindowSec = Math.ceil((SPAWN_WINDOW_MS - (now - srv.estimatedSpawnAt)) / 1000);
	}
	return Math.max(explicitSec, spawnWindowSec);
}

function matchesMode(srv, mode) {
	const m = String(mode || "BOTH").toUpperCase();
	if (m === "BOTH") return true;
	if (m === "HYDRA") return srv.isHydra === true;
	if (m === "SEAKING") return srv.isHydra !== true;
	return true;
}

function sendJson(res, status, data) {
	const body = JSON.stringify(data);
	res.writeHead(status, {
		"Content-Type": "application/json; charset=utf-8",
		"Access-Control-Allow-Origin": "*",
		"Access-Control-Allow-Headers": "Content-Type, x-api-key",
		"Access-Control-Allow-Methods": "GET, POST, OPTIONS",
	});
	res.end(body);
}

function readJsonBody(req) {
	return new Promise((resolve, reject) => {
		let raw = "";
		req.on("data", (chunk) => {
			raw += chunk;
			if (raw.length > 1024 * 1024) {
				reject(new Error("Payload too large"));
				req.destroy();
			}
		});
		req.on("end", () => {
			if (!raw) return resolve({});
			try {
				resolve(JSON.parse(raw));
			} catch {
				reject(new Error("Invalid JSON"));
			}
		});
		req.on("error", reject);
	});
}

function checkAuth(req) {
	if (!API_KEY) return true;
	return req.headers["x-api-key"] === API_KEY;
}

const server = http.createServer(async (req, res) => {
	if (req.method === "OPTIONS") {
		return sendJson(res, 204, {});
	}

	if (!checkAuth(req)) {
		return sendJson(res, 401, { ok: false, error: "Unauthorized" });
	}

	const url = new URL(req.url, `http://${req.headers.host || "localhost"}`);
	const pathname = url.pathname;
	const now = Date.now();
	cleanupServers();

	// 1. Health check
	if (req.method === "GET" && pathname === "/health") {
		return sendJson(res, 200, { ok: true, servers: servers.size, time: now });
	}

	// 2. Báo cáo thông tin PoseIsland từ account trong game
	if (req.method === "POST" && pathname === "/api/report") {
		try {
			const body = await readJsonBody(req);
			const jobId = String(body.jobId || "").trim();
			if (!jobId) {
				return sendJson(res, 400, { ok: false, error: "Missing jobId" });
			}

			const existing = servers.get(jobId) || {
				jobId,
				assignments: {},
				lootedBy: {},
				chestExpiresAt: 0,
			};

			const poseSec =
				typeof body.poseSec === "number" && body.poseSec >= 0 ? body.poseSec : null;
			const bossAlive = Boolean(body.bossAlive);
			const hasChest = Boolean(body.hasChest);
			const chestCount = Number(body.chestCount || 0);
			const bossJustDied = existing.bossAlive === true && bossAlive === false;

			existing.placeId = Number(body.placeId || existing.placeId || 0);
			existing.poseText = String(body.poseText || existing.poseText || "--:--");
			existing.poseSec = poseSec;
			existing.isHydra = Boolean(body.isHydra);
			existing.bossType = existing.isHydra ? "HYDRA" : "SEAKING";
			existing.bossAlive = bossAlive;
			existing.islandSpawned = Boolean(body.islandSpawned);
			existing.players = Number(body.players ?? existing.players ?? 0);
			existing.maxPlayers = Number(body.maxPlayers ?? existing.maxPlayers ?? 12);
			if (existing.players < existing.maxPlayers) {
				existing.fullUntil = 0;
			}
			existing.reporter = String(body.reporter || existing.reporter || "unknown");
			existing.updatedAt = now;

			if (bossAlive) {
				existing.estimatedSpawnAt = now;
				existing.chestExpiresAt = 0;
				existing.chestCount = 0;
				existing.deadCycleUntil = 0;
			} else {
				if (poseSec !== null) {
					existing.estimatedSpawnAt = now + poseSec * 1000;
					if (poseSec > 0) {
						existing.deadCycleUntil = 0;
					}
					if (poseSec > 60) {
						existing.lootedBy = {};
					}
				}
				const reporterName = String(body.reporter || "").trim();
				const reporterAlreadyLooted = Boolean(
					reporterName && existing.lootedBy && existing.lootedBy[reporterName] > now
				);
				if (bossJustDied) {
					existing.chestExpiresAt = now + CHEST_DURATION_MS;
				} else if (hasChest) {
					if (!existing.chestExpiresAt || existing.chestExpiresAt <= now) {
						existing.chestExpiresAt = now + FOUND_CHEST_DURATION_MS;
					}
				} else if (!reporterAlreadyLooted) {
					existing.chestExpiresAt = 0;
					existing.chestCount = 0;
				}
				if (hasChest) {
					existing.chestCount = Math.max(1, chestCount);
				}
			}

			// Nếu người báo cáo đang ở trong server này, giữ slot cho họ luôn
			if (body.reporter) {
				existing.assignments[String(body.reporter)] = now + ASSIGN_TTL_MS;
			}

			servers.set(jobId, existing);
			dbDirty = true;

			return sendJson(res, 200, {
				ok: true,
				jobId,
				totalServers: servers.size,
				remainingSec: getRemainingSec(existing, now),
				bossType: existing.bossType,
			});
		} catch (err) {
			return sendJson(res, 400, { ok: false, error: err.message });
		}
	}

	// 3. Gán server sắp ra boss cho account
	if (req.method === "GET" && pathname === "/api/assign") {
		const account = String(url.searchParams.get("account") || "anon").trim();
		const mode = String(url.searchParams.get("mode") || "BOTH").toUpperCase();
		const leadSec = Number(url.searchParams.get("leadSec") || 120);
		const hydraLeadSec = Number(url.searchParams.get("hydraLeadSec") || 300);
		const minServers = Number(url.searchParams.get("minServers") || 0);
		const resumeScanBelow = Number(url.searchParams.get("resumeScanBelow") || 0);
		const hydraMinServers = Number(url.searchParams.get("hydraMinServers") || 0);
		const hydraResumeBelow = Number(url.searchParams.get("hydraResumeBelow") || 0);
		const currentJobId = String(url.searchParams.get("currentJobId") || "").trim();

		let hydraTotal = 0;
		for (const srv of servers.values()) {
			if (srv.isHydra === true) hydraTotal++;
		}

		let apiUnlockedNow = true;
		if (mode === "HYDRA" && hydraMinServers > 0) {
			if (!hydraApiAssignUnlocked && hydraTotal >= hydraMinServers) {
				hydraApiAssignUnlocked = true;
			} else if (hydraApiAssignUnlocked && hydraResumeBelow > 0 && hydraTotal < hydraResumeBelow) {
				hydraApiAssignUnlocked = false;
			}
			apiUnlockedNow = hydraApiAssignUnlocked;
		} else if (minServers > 0) {
			if (!apiAssignUnlocked && servers.size >= minServers) {
				apiAssignUnlocked = true;
			} else if (apiAssignUnlocked && resumeScanBelow > 0 && servers.size < resumeScanBelow) {
				apiAssignUnlocked = false;
			}
			apiUnlockedNow = apiAssignUnlocked;
		}

		const candidates = [];

		for (const srv of servers.values()) {
			if (srv.jobId === currentJobId) continue;
			if (!matchesMode(srv, mode)) continue;
			const isLikelyFull =
				Boolean(srv.fullUntil && srv.fullUntil > now) ||
				(srv.maxPlayers > 0 &&
					srv.players >= srv.maxPlayers &&
					now - (srv.updatedAt || 0) < 20 * 1000);

			const chestRemainingSec = getChestRemainingSec(srv, now);
			const alreadyLooted = Boolean(srv.lootedBy && srv.lootedBy[account] > now);
			if (alreadyLooted) continue;
			const chestActive = chestRemainingSec >= MIN_CHEST_ASSIGN_SEC;

			const remainingSec = getRemainingSec(srv, now);
			const isDeadCycle = Boolean(srv.deadCycleUntil && srv.deadCycleUntil > now);
			const spawnFresh =
				!isDeadCycle &&
				typeof srv.estimatedSpawnAt === "number" &&
				now - srv.estimatedSpawnAt <= SPAWN_WINDOW_MS;
			const targetLeadSec = srv.isHydra ? hydraLeadSec : leadSec;
			const upcomingReady =
				remainingSec !== null &&
				((remainingSec > 0 && remainingSec <= targetLeadSec) ||
					(remainingSec === 0 && spawnFresh));

			if (!srv.bossAlive && !chestActive && !upcomingReady) continue;

			// Khi chưa mở khóa ngưỡng gom, vẫn ưu tiên gán ngay nếu là Hydra (Rương / Boss sống / Boss sắp ra) còn trống chỗ
			if (!apiUnlockedNow) {
				if (!(srv.isHydra === true && !isLikelyFull)) continue;
			}

			const assignedCount = Object.keys(srv.assignments || {}).length;

			candidates.push({
				srv,
				isLikelyFull,
				remainingSec: remainingSec ?? 0,
				spawnAt: typeof srv.estimatedSpawnAt === "number" ? srv.estimatedSpawnAt : (srv.updatedAt || now),
				chestActive,
				chestRemainingSec,
				assignedCount,
			});
		}

		if (candidates.length === 0) {
			return sendJson(res, 200, {
				ok: true,
				assigned: false,
				apiUnlocked: apiUnlockedNow,
				totalServers: servers.size,
				hydraTotal,
				minServers,
				resumeScanBelow,
				hydraMinServers,
				hydraResumeBelow,
				reason: apiUnlockedNow ? "No server ready within leadSec" : "Collecting servers before API assign",
			});
		}

		// Ưu tiên: Server còn trống trước -> Toàn bộ nhóm Hydra -> Nhóm Sea King
		// Trong nhóm cùng có rương: chia đều acc (ít acc được gán nhất trước -> rương sắp hết giờ nhất trước)
		candidates.sort((a, b) => {
			if (a.isLikelyFull !== b.isLikelyFull) return a.isLikelyFull ? 1 : -1;
			if (Boolean(a.srv.isHydra) !== Boolean(b.srv.isHydra)) return a.srv.isHydra ? -1 : 1;
			if (a.chestActive !== b.chestActive) return a.chestActive ? -1 : 1;
			if (a.chestActive && b.chestActive) {
				if (a.assignedCount !== b.assignedCount) return a.assignedCount - b.assignedCount;
				return a.chestRemainingSec - b.chestRemainingSec;
			}
			if (a.srv.bossAlive !== b.srv.bossAlive) return a.srv.bossAlive ? -1 : 1;
			if (a.spawnAt !== b.spawnAt) return a.spawnAt - b.spawnAt;
			return a.assignedCount - b.assignedCount;
		});

		const picked = candidates[0];
		picked.srv.assignments[account] = now + ASSIGN_TTL_MS;
		dbDirty = true;

		const serverList = candidates.map((c) => ({
			jobId: c.srv.jobId,
			placeId: c.srv.placeId,
			bossType: c.srv.bossType,
			isHydra: c.srv.isHydra,
			bossAlive: c.srv.bossAlive,
			hasChest: c.chestActive,
			chestRemainingSec: c.chestRemainingSec,
			islandSpawned: c.srv.islandSpawned,
			remainingSec: c.remainingSec,
			players: c.srv.players,
			maxPlayers: c.srv.maxPlayers,
			assignedAccounts: Object.keys(c.srv.assignments || {}),
		}));

		return sendJson(res, 200, {
			ok: true,
			assigned: true,
			apiUnlocked: apiUnlockedNow,
			totalServers: servers.size,
			hydraTotal,
			candidatesCount: serverList.length,
			servers: serverList,
			jobId: picked.srv.jobId,
			placeId: picked.srv.placeId,
			bossType: picked.srv.bossType,
			isHydra: picked.srv.isHydra,
			bossAlive: picked.srv.bossAlive,
			hasChest: picked.chestActive,
			chestRemainingSec: picked.chestRemainingSec,
			islandSpawned: picked.srv.islandSpawned,
			remainingSec: picked.remainingSec,
			players: picked.srv.players,
			maxPlayers: picked.srv.maxPlayers,
			assignedAccounts: Object.keys(picked.srv.assignments),
		});
	}

	// 4. Nhả slot hoặc báo server đã xong (boss chết / server full)
	if (req.method === "POST" && pathname === "/api/release") {
		try {
			const body = await readJsonBody(req);
			const jobId = String(body.jobId || "").trim();
			const account = String(body.account || "").trim();
			const reason = String(body.reason || "released");

			const srv = servers.get(jobId);
			if (srv) {
				if (account && srv.assignments) {
					delete srv.assignments[account];
				}
				if (reason === "boss_dead" || reason === "chest_looted") {
					if (srv.bossAlive) {
						srv.bossAlive = false;
						if (!srv.chestExpiresAt || srv.chestExpiresAt <= now) {
							srv.chestExpiresAt = now + CHEST_DURATION_MS;
						}
					}
					if (account) {
						if (!srv.lootedBy) srv.lootedBy = {};
						srv.lootedBy[account] = now + 6 * 60 * 1000;
					}
				}
				if (reason === "leaving") {
					if (srv.players > 0) {
						srv.players = Math.max(0, srv.players - 1);
					}
					srv.fullUntil = 0;
				}
				if (reason === "chest_empty") {
					const alreadyLooted = Boolean(account && srv.lootedBy && srv.lootedBy[account] > now);
					if (!alreadyLooted) {
						srv.chestExpiresAt = 0;
						srv.chestCount = 0;
						srv.bossAlive = false;
						srv.deadCycleUntil = now + SPAWN_WINDOW_MS;
					}
				}
				if (reason === "full") {
					srv.fullUntil = now + FULL_COOLDOWN_MS;
				}
				if (reason === "teleport_fail") {
					srv.fullUntil = now + 15 * 1000;
				}
				dbDirty = true;
			}
			return sendJson(res, 200, { ok: true });
		} catch (err) {
			return sendJson(res, 400, { ok: false, error: err.message });
		}
	}

	// 5. Xem toàn bộ server đang lưu
	if (req.method === "GET" && pathname === "/api/servers") {
		const list = [];
		for (const srv of servers.values()) {
			list.push({
				jobId: srv.jobId,
				placeId: srv.placeId,
				bossType: srv.bossType,
				poseText: srv.poseText,
				remainingSec: getRemainingSec(srv, now),
				bossAlive: srv.bossAlive,
				hasChest: getChestRemainingSec(srv, now) > 0,
				chestRemainingSec: getChestRemainingSec(srv, now),
				islandSpawned: srv.islandSpawned,
				players: srv.players,
				maxPlayers: srv.maxPlayers,
				assignedAccounts: Object.keys(srv.assignments || {}),
				updatedAgoSec: Math.floor((now - srv.updatedAt) / 1000),
			});
		}
		list.sort((a, b) => (a.remainingSec ?? 999999) - (b.remainingSec ?? 999999));
		return sendJson(res, 200, { ok: true, count: list.length, servers: list });
	}

	return sendJson(res, 404, { ok: false, error: "Not found" });
});

loadDb();
setInterval(() => {
	cleanupServers();
	saveDbIfDirty();
}, 5000);

server.listen(PORT, () => {
	console.log(`[PoseIsland API] Listening on http://0.0.0.0:${PORT}`);
});
