SWEP.Category             = "AOT(진격의거인)"
SWEP.PrintName 		      = "cannon" 
SWEP.ViewModelFlip        = true
SWEP.ViewModel			  = "models/titan/v_cannon_fix.mdl"
SWEP.WorldModel			  = "models/titan/v_cannon_fix.mdl"
SWEP.HoldType             = "pistol"
SWEP.Base 				  = "3dmg_base"
SWEP.Spawnable 		      = true 
SWEP.AdminSpawnable       = true 
SWEP.SetWeaponHoldType    = ( pistol )

SWEP.ShowWorldModel       = true
SWEP.Speed                = 0
SWEP.MAXSpeed             = 2200
SWEP.MINSpeed             = 1500
SWEP.WElements = {
	["3d_maneuver"]  = { type = "Model", model = "models/hatana/snk_gear_f.mdl", bone = "ValveBiped.Bip01_Spine", rel = "", pos = Vector(-48.637, -4.092, 0.455), angle = Angle(90, -168.75, -13.296), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 1, bodygroup = {} }
}

local Shoot = Sound("explosion.wav")

function SWEP:PrimaryAttack()
    if not self:CanPrimaryAttack() then return end
    self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    self.Owner:SetAnimation(PLAYER_ATTACK1)
    self.Owner:DrawViewModel(true)
	self.Weapon:SetNextPrimaryFire( CurTime() + 3 )
	self:EmitSound( Shoot )
	
	local spread = VectorRand() * (self.Owner:GetVelocity():Length() / 1200)
	local tr = self.Owner:GetEyeTrace()
	local bullet = {}
	bullet.Attacker = self.Owner
	bullet.Num      = 1
	bullet.Src      = self.Owner:GetShootPos()
	bullet.Dir      = self.Owner:GetAimVector()
	bullet.Spread   = spread
	bullet.Tracer	= 0
	bullet.Force    = 35000
	bullet.Damage   = 50
	bullet.Callback = function(att, tr, dmginfo)
	    local effectdata = EffectData()
	    effectdata:SetOrigin( tr.HitPos )
	    util.Effect( "HelicopterMegaBomb", effectdata )
	end
	self.Owner:FireBullets( bullet ) 
end
  
function SWEP:SecondaryAttack()
end

if SERVER then return end

SWEP.WepSelectIcon = Material( "selection/cannon.png" )

function SWEP:DrawWeaponSelection( x, y, w, h, a )
	surface.SetDrawColor( 255, 255, 255, a )
	surface.SetMaterial( self.WepSelectIcon )
	
	local size = math.min( w, h )
	surface.DrawTexturedRect( x + w / 2 - size / 2, y, size, size )
end