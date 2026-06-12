-- Maid: tracks tasks (Instances, RBXScriptConnections, functions, threads,
-- nested Maids, or tables with Destroy/Disconnect) and cleans them up in
-- one call. Common Roblox pattern; this is a minimal version, not a port
-- of Quenty's Maid — feel free to expand as your project needs.
--
-- Note: task parameters are named `job` so the Luau `task` library stays
-- reachable for `task.cancel`.

local Maid = {}
Maid.__index = Maid

setmetatable(Maid, {
	__tostring = function() return "Maid" end,
})

local function isSupported(job)
	local kind = typeof(job)
	if kind == "function" or kind == "RBXScriptConnection"
		or kind == "Instance" or kind == "thread" then
		return true
	end
	if kind == "table" then
		return type(job.DoCleaning) == "function"
			or type(job.Destroy) == "function"
			or type(job.Disconnect) == "function"
	end
	return false
end

local function assertJob(job)
	if job == nil then
		error("Maid: task cannot be nil", 3)
	end
	if not isSupported(job) then
		error("Maid: unsupported task type '" .. typeof(job)
			.. "' (expected function, RBXScriptConnection, Instance, thread, "
			.. "or a table with DoCleaning/Destroy/Disconnect)", 3)
	end
end

local function cleanOne(job)
	local kind = typeof(job)
	if kind == "function" then
		job()
	elseif kind == "RBXScriptConnection" then
		job:Disconnect()
	elseif kind == "Instance" then
		job:Destroy()
	elseif kind == "thread" then
		task.cancel(job)
	elseif kind == "table" then
		if type(job.DoCleaning) == "function" then
			job:DoCleaning()
		elseif type(job.Destroy) == "function" then
			job:Destroy()
		elseif type(job.Disconnect) == "function" then
			job:Disconnect()
		end
	end
end

-- Isolate each task: one throwing task must not leak the rest.
local function cleanJob(job)
	local ok, err = pcall(cleanOne, job)
	if not ok then
		warn("Maid: task cleanup errored: " .. tostring(err))
	end
end

function Maid.new(...)
	local self = setmetatable({}, Maid)
	return self:constructor(...) or self
end

Maid.__ctorParams = {}
Maid.__interfaces = {}

function Maid:constructor()
	self._tasks = {}  -- insertion-ordered entries: { job = ..., key = ...? }
	self._index = {}  -- key -> entry (live keyed slots)
end

function Maid:GiveTask(job)
	assertJob(job)
	table.insert(self._tasks, { job = job })
end

-- Keyed slots: `maid["key"] = job` (C# indexer lowers to set_Item/get_Item).
-- Replacing a key cleans the old task; assigning nil cleans and clears.
function Maid:set_Item(key, job)
	local entry = self._index[key]
	if entry ~= nil then
		local old = entry.job
		if job ~= nil then
			assertJob(job)
			entry.job = job -- keeps original insertion position
		else
			entry.job = nil
			self._index[key] = nil
		end
		if old ~= nil then
			cleanJob(old)
		end
	elseif job ~= nil then
		assertJob(job)
		entry = { job = job, key = key }
		table.insert(self._tasks, entry)
		self._index[key] = entry
	end
end

function Maid:get_Item(key)
	local entry = self._index[key]
	if entry ~= nil then
		return entry.job
	end
	return nil
end

function Maid:DoCleaning()
	-- Snapshot + clear first so a task that schedules another task
	-- during cleanup doesn't accidentally fire it under this pass.
	local pending = self._tasks
	self._tasks = {}
	self._index = {}

	for _, entry in ipairs(pending) do
		if entry.job ~= nil then
			cleanJob(entry.job)
		end
	end
end

function Maid:Destroy()
	self:DoCleaning()
end

return Maid
