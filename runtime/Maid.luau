-- Maid: tracks tasks (Instances, RBXScriptConnections, functions, or
-- nested Maids) and cleans them up in one call. Common Roblox pattern;
-- this is a minimal version, not a port of Quenty's Maid — feel free
-- to expand as your project needs.

local Maid = {}
Maid.__index = Maid

function Maid.new()
	local self = setmetatable({}, Maid)
	self._tasks = {}
	return self
end

function Maid:GiveTask(task)
	table.insert(self._tasks, task)
end

function Maid:DoCleaning()
	-- Snapshot + clear first so a task that schedules another task
	-- during cleanup doesn't accidentally fire it under this pass.
	local pending = self._tasks
	self._tasks = {}

	for _, task in ipairs(pending) do
		local kind = typeof(task)
		if kind == "function" then
			task()
		elseif kind == "RBXScriptConnection" then
			task:Disconnect()
		elseif kind == "Instance" then
			task:Destroy()
		elseif kind == "table" and type(task.DoCleaning) == "function" then
			-- Allow nested Maids without forcing a specific class check.
			task:DoCleaning()
		end
	end
end

function Maid:Destroy()
	self:DoCleaning()
end

return Maid
