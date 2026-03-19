if (SERVER) then
	AddCSLuaFile("lua/autorun/3d maneuver gear.lua")
end

SWEP.Category				= "AOT(진격의거인)"
SWEP.Author				    = "jsw0244"
SWEP.Contact				= "dogo5623@naver.com"
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.DrawCrosshair			= true		
SWEP.ViewModelFOV			= 75		
SWEP.ViewModelFlip			= false
SWEP.Spawnable				= false
SWEP.AdminSpawnable			= false
SWEP.HoldType               = "knife"
SWEP.Slot                   = 1
SWEP.SlotPos                = 1

SWEP.ShowViewModel          = true
SWEP.ShowWorldModel         = false
SWEP.ViewModelBoneMods      = {}
SWEP.FiresUnderwater        = true 
SWEP.Primary.Automatic      = false
SWEP.Primary.Ammo           = ""
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = ""
SWEP.Speed                  = 0
SWEP.MAXSpeed               = 0
SWEP.MINSpeed               = 0

local Wire                  = Material('cable/new_cable_lit')
local WireMove              = Sound("wire_move.wav")
local WireShoot             = Sound("wire_shoot.wav")

function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
	self:SetVar( "anker" , false )
	
	if CLIENT then
	
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) 
		self:CreateModels(self.WElements) 
		
		if IsValid(self.Owner) then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					vm:SetColor(Color(255,255,255,1))
					vm:SetMaterial("Debug/hsv")			
				end
			end
		end
		
	end

end

function SWEP:Holster()
	self:SetVar( "anker" , false )
	self:ValidAnkerRemove()
	
	if CLIENT and IsValid(self.Owner) then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	
	return true
end

function SWEP:OnRemove()
	self:Holster()
end

if CLIENT then

	SWEP.vRenderOrder = nil
	function SWEP:ViewModelDrawn()
		
		local vm = self.Owner:GetViewModel()
		
		if !IsValid(vm) then return end
		
		if (!self.VElements) then return end
		
		self:UpdateBonePositions(vm)

		if (!self.vRenderOrder) then
			
			self.vRenderOrder = {}

			for k, v in pairs( self.VElements ) do
				if (v.type == "Model") then
					table.insert(self.vRenderOrder, 1, k)
				elseif (v.type == "Sprite" or v.type == "Quad") then
					table.insert(self.vRenderOrder, k)
				end
			end
			
		end

		for k, name in ipairs( self.vRenderOrder ) do
		
			local v = self.VElements[name]
			if (!v) then self.vRenderOrder = nil break end
			if (v.hide) then continue end
			
			local model = v.modelEnt
			local sprite = v.spriteMaterial
			
			if (!v.bone) then continue end
			
			local pos, ang = self:GetBoneOrientation( self.VElements, v, vm )
			
			if (!pos) then continue end
			
			if (v.type == "Model" and IsValid(model)) then

				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
				end
				
				if (v.skin and v.skin != model:GetSkin()) then
					model:SetSkin(v.skin)
				end
				
				if (v.bodygroup) then
					for k, v in pairs( v.bodygroup ) do
						if (model:GetBodygroup(k) != v) then
							model:SetBodygroup(k, v)
						end
					end
				end
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(true)
				end
				
				render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
				render.SetBlend(v.color.a/255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(false)
				end
				
			elseif (v.type == "Sprite" and sprite) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
				
			elseif (v.type == "Quad" and v.draw_func) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func( self )
				cam.End3D2D()

			end
		end
	end

	SWEP.wRenderOrder = nil
	function SWEP:DrawWorldModel()
	
		if (self.ShowWorldModel == nil or self.ShowWorldModel) then
			self:DrawModel()
		end
		
		if (!self.WElements) then return end
		
		if (!self.wRenderOrder) then

			self.wRenderOrder = {}

			for k, v in pairs( self.WElements ) do
				if (v.type == "Model") then
					table.insert(self.wRenderOrder, 1, k)
				elseif (v.type == "Sprite" or v.type == "Quad") then
					table.insert(self.wRenderOrder, k)
				end
			end

		end
		
		if (IsValid(self.Owner)) then
			bone_ent = self.Owner
		else
			bone_ent = self
		end
		
		for k, name in pairs( self.wRenderOrder ) do
		
			local v = self.WElements[name]
			if (!v) then self.wRenderOrder = nil break end
			if (v.hide) then continue end
			
			local pos, ang
			
			if (v.bone) then
				pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent )
			else
				pos, ang = self:GetBoneOrientation( self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand" )
			end
			
			if (!pos) then continue end
			
			local model = v.modelEnt
			local sprite = v.spriteMaterial
			
			if (v.type == "Model" and IsValid(model)) then

				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
				end
				
				if (v.skin and v.skin != model:GetSkin()) then
					model:SetSkin(v.skin)
				end
				
				if (v.bodygroup) then
					for k, v in pairs( v.bodygroup ) do
						if (model:GetBodygroup(k) != v) then
							model:SetBodygroup(k, v)
						end
					end
				end
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(true)
				end
				
				render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
				render.SetBlend(v.color.a/255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(false)
				end
				
			elseif (v.type == "Sprite" and sprite) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
				
			elseif (v.type == "Quad" and v.draw_func) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func( self )
				cam.End3D2D()

			end
			
		end
		
	end

	function SWEP:GetBoneOrientation( basetab, tab, ent, bone_override )
		
		local bone, pos, ang
		if (tab.rel and tab.rel != "") then
			
			local v = basetab[tab.rel]
			
			if (!v) then return end
	
			pos, ang = self:GetBoneOrientation( basetab, v, ent )
			
			if (!pos) then return end
			
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
		else
		
			bone = ent:LookupBone(bone_override or tab.bone)

			if (!bone) then return end
			
			pos, ang = Vector(0,0,0), Angle(0,0,0)
			local m = ent:GetBoneMatrix(bone)
			if (m) then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end
			
			if (IsValid(self.Owner) and self.Owner:IsPlayer() and 
				ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
				ang.r = -ang.r
			end
		
		end
		
		return pos, ang
	end

	function SWEP:CreateModels( tab )

		if (!tab) then return end
		for k, v in pairs( tab ) do
			if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and 
					string.find(v.model, ".mdl") and file.Exists (v.model, "GAME") ) then
				
				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if (IsValid(v.modelEnt)) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end
				
			elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite) 
				and file.Exists ("materials/"..v.sprite..".vmt", "GAME")) then
				
				local name = v.sprite.."-"
				local params = { ["$basetexture"] = v.sprite }
				local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
				for i, j in pairs( tocheck ) do
					if (v[j]) then
						params["$"..j] = 1
						name = name.."1"
					else
						name = name.."0"
					end
				end

				v.createdSprite = v.sprite
				v.spriteMaterial = CreateMaterial(name,"UnlitGeneric",params)
				
			end
		end
		
	end
	
	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		
		if self.ViewModelBoneMods then
			
			if (!vm:GetBoneCount()) then return end
			
			local loopthrough = self.ViewModelBoneMods
			if (!hasGarryFixedBoneScalingYet) then
				allbones = {}
				for i=0, vm:GetBoneCount() do
					local bonename = vm:GetBoneName(i)
					if (self.ViewModelBoneMods[bonename]) then 
						allbones[bonename] = self.ViewModelBoneMods[bonename]
					else
						allbones[bonename] = { 
							scale = Vector(1,1,1),
							pos = Vector(0,0,0),
							angle = Angle(0,0,0)
						}
					end
				end
				
				loopthrough = allbones
			end
			
			for k, v in pairs( loopthrough ) do
				local bone = vm:LookupBone(k)
				if (!bone) then continue end
				
				local s = Vector(v.scale.x,v.scale.y,v.scale.z)
				local p = Vector(v.pos.x,v.pos.y,v.pos.z)
				local ms = Vector(1,1,1)
				if (!hasGarryFixedBoneScalingYet) then
					local cur = vm:GetBoneParent(bone)
					while(cur >= 0) do
						local pscale = loopthrough[vm:GetBoneName(cur)].scale
						ms = ms * pscale
						cur = vm:GetBoneParent(cur)
					end
				end
				
				s = s * ms
				
				if vm:GetManipulateBoneScale(bone) != s then
					vm:ManipulateBoneScale( bone, s )
				end
				if vm:GetManipulateBoneAngles(bone) != v.angle then
					vm:ManipulateBoneAngles( bone, v.angle )
				end
				if vm:GetManipulateBonePosition(bone) != p then
					vm:ManipulateBonePosition( bone, p )
				end
			end
		else
			self:ResetBonePositions(vm)
		end
		   
	end
	 
	function SWEP:ResetBonePositions(vm)
		
		if (!vm:GetBoneCount()) then return end
		for i=0, vm:GetBoneCount() do
			vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
			vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
			vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
		end
		
	end
	function table.FullCopy( tab )

		if (!tab) then return nil end
		
		local res = {}
		for k, v in pairs( tab ) do
			if (type(v) == "table") then
				res[k] = table.FullCopy(v)
			elseif (type(v) == "Vector") then
				res[k] = Vector(v.x, v.y, v.z)
			elseif (type(v) == "Angle") then
				res[k] = Angle(v.p, v.y, v.r)
			else
				res[k] = v
			end
		end
		
		return res
		
	end
	
end

function SWEP:Deploy()
    local ply = self:GetOwner()
	self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
	self.Weapon:SetNextPrimaryFire( CurTime() + 0.5 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 0.5 )
			
	return true
end

function SWEP:RemoveAnker() 
    if self:GetVar( "anker" ) then
	    self:ValidAnkerRemove()
	    self:SetVar( "anker", false )
	end
end 

function SWEP:ValidAnkerRemove()
	if IsValid( self.Main )   then  self.Main:Remove()                 end
	if IsValid( self.Rope )   then  self.Rope:Remove()  self.Rope=nil  end
	if IsValid( self.Rope2 )  then  self.Rope2:Remove() self.Rope2=nil end
end

function SWEP:Reload()
	self:RemoveAnker()
end
   
function SWEP:Think()
    if self.Owner:KeyDown(IN_USE) then
	    self:ShootAnker()
	end
	
	if !self:GetVar( "anker" ) then
	    self:ValidAnkerRemove()
	else
	    if not IsValid( self.Main ) then
	        self:SetVar( "anker" , false )
	        self:ValidAnkerRemove()
			self.trail = nil
        else			   
	        if self.Main:GetNetworkedBool("Colide") then
		        local AnkerPos    = self.Main:GetPos()
	            local AnkerAngle  = self.Main:GetAngles()
		        local AnkerPos    = AnkerPos + (AnkerAngle:Up() * -40) + (AnkerAngle:Forward() * -30) + (AnkerAngle:Right() * -0)
		        local NormalPos   = (AnkerPos - self.Owner:GetPos()):GetNormalized()
		        local Distance    = AnkerPos:Distance( self.Owner:GetPos() ) 
                local bone        = self.Owner:LookupBone("ValveBiped.Bip01_Spine")
		        local position, angles = self.Owner:GetBonePosition( bone )
		
		        if Distance > 50 then
				    if self:GetOwner():KeyDown(IN_SPEED) then
	                    self.Speed = self.MAXSpeed
	                else
	                    self.Speed = self.MINSpeed
	                end
					if IsValid( self.Main.target ) then 
					    if self.Main.target:IsPlayer() then 
						    if self.Main.target:Health() <= 0 then return end
						end
					end
	                self.Owner:SetLocalVelocity( NormalPos * self.Speed )
		        else
		            self.Owner:SetLocalVelocity( ((AnkerPos + (self.Main:GetForward() * -30)) - self.Owner:GetPos()) * 50 )
		        end
		   
		        if self.Main:GetNetworkedBool("Sound") then
                    self.Owner:EmitSound( WireMove )
		            self.Main:SetNetworkedBool("Sound",false) 
                end  
	        end
	    end
	end
end 
  
function SWEP:ShootAnker() 
    if SERVER then
	    if !self:GetVar( "anker" ) then
		
		self.Owner:EmitSound( WireShoot )
		
		local Bone  = self.Owner:LookupBone( "ValveBiped.Bip01_Head1" )
		local Spine = self.Owner:LookupBone("ValveBiped.Bip01_Spine")
		
		if Bone and Spine then
		    hpos, hang = self.Owner:GetBonePosition( Bone )
		    spos, sang = self.Owner:GetBonePosition( Spine )
	    end
		
		self.Main = ents.Create( "anker" )
	    self.Main:SetPhysicsAttacker( self.Owner )
	    self.Main:SetAngles( self.Owner:EyeAngles() )
	    self.Main:SetOwner( self.Owner )
		self.Main:SetPos( hpos + (hang:Up() * -0) + (hang:Forward() * -0) + (hang:Right() * 0) )
		self.Main:Spawn()
		
	    local End        = spos + (sang:Up() * 8) + (sang:Forward() * 0) + (sang:Right() * 0)
	    local End2       = spos + (sang:Up() * -8) + (sang:Forward() * 0) + (sang:Right() * 0)
	    local AnkerPos   = self.Main:GetPos()
	    local AnkerAngle = self.Main:GetAngles()
	    local LeftWire   = AnkerPos + (AnkerAngle:Up() * 0) + (AnkerAngle:Forward() * -25) + (AnkerAngle:Right() * -20)
	    local RightWire  = AnkerPos + (AnkerAngle:Up() * 0) + (AnkerAngle:Forward() * -25) + (AnkerAngle:Right() * 20)
		self.Rope        = constraint.Elastic(self.Owner, self.Main, 0, 0, self.Owner:WorldToLocal(End2), self.Main:WorldToLocal(RightWire), 0, 0, 0, "cable/new_cable_lit", 0.8, 0)
		self.Rope2       = constraint.Elastic(self.Owner, self.Main, 0, 0, self.Owner:WorldToLocal(End),  self.Main:WorldToLocal(LeftWire),  0, 0, 0, "cable/new_cable_lit", 0.8, 0)
		self:SetVar( "anker", true )
		end
	end
end