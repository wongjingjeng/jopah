-- Lazily creates/finds shared RemoteEvents under ReplicatedStorage.RemoteEvents.
-- Server code should call Remotes.get(name); client code should call Remotes.wait(name).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local remotesFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "RemoteEvents"
	remotesFolder.Parent = ReplicatedStorage
end

function Remotes.get(name)
	local remote = remotesFolder:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = remotesFolder
	end
	return remote
end

function Remotes.wait(name)
	return remotesFolder:WaitForChild(name)
end

return Remotes
