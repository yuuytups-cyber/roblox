local Tool = script.Parent
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local DAMAGE_AMOUNT = 25
local HIT_COOLDOWN = 1
local MAX_HITS = 3

local hitCounts = {}
local lastHit = {}

local function onActivated()
	local character = Tool.Parent
	local humanoid = character:FindFirstChild("Humanoid")
	local player = Players:GetPlayerFromCharacter(character)
	
	if not humanoid or not player then return end
	
	-- Play attack animation
	local animation = Tool:FindFirstChild("AttackAnimation")
	if animation then
		local animTrack = humanoid:LoadAnimation(animation)
		animTrack:Play()
	end
	
	-- Check for hit
	local handle = Tool:FindFirstChild("Handle")
	if handle then
		local ray = Ray.new(handle.Position, handle.CFrame.LookVector * 4)
		local hit, pos = workspace:FindPartOnRay(ray, character)
		
		if hit then
			local hitCharacter = hit.Parent
			local hitHumanoid = hitCharacter:FindFirstChild("Humanoid")
			local hitPlayer = Players:GetPlayerFromCharacter(hitCharacter)
			
			if hitHumanoid and hitPlayer then
				-- Check cooldown
				if lastHit[hitPlayer] and tick() - lastHit[hitPlayer] < HIT_COOLDOWN then
					return
				end
				
				-- Update hit count
				hitCounts[hitPlayer] = (hitCounts[hitPlayer] or 0) + 1
				lastHit[hitPlayer] = tick()
				
				-- Deal damage
				hitHumanoid:TakeDamage(DAMAGE_AMOUNT)
				
				-- Check if max hits reached
				if hitCounts[hitPlayer] >= MAX_HITS then
					-- Ragdoll effect
					for _, part in pairs(hitCharacter:GetChildren()) do
						if part:IsA("BasePart") then
							part.Anchored = false
							local force = Instance.new("BodyVelocity")
							force.Velocity = Vector3.new(math.random(-20, 20), 10, math.random(-20, 20))
							force.Parent = part
							Debris:AddItem(force, 0.1)
						end
					end
					
					-- Reset hit count
					hitCounts[hitPlayer] = 0
				end
			end
		end
	end
end

Tool.Activated:Connect(onActivated)