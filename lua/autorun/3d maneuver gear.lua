if (SERVER) then
    resource.AddFile( "sound/slash.wav" )
    resource.AddFile( "sound/wire.wav" )
    resource.AddFile( "sound/wire_hit.wav" )
    resource.AddFile( "sound/wire_move.wav" )
    resource.AddFile( "sound/wire_shoot.wav" )
    resource.AddFile( "sound/explosion.wav" )
    resource.AddFile( "sound/gtsfootstep.wav" )
    resource.AddFile( "sound/gtsimpact.wav" )
    resource.AddFile( "sound/gtssteam.wav" )
    resource.AddFile( "sound/gtsswing.wav" )
    resource.AddFile( "sound/larger.wav" )
end

hook.Add("GetFallDamage", "GearGetFallDamage", 
function( ply, speed )
    if ply:GetActiveWeapon():IsValid() then
	    if ply:GetActiveWeapon():GetClass() == "3dmg_expert"   or 
		   ply:GetActiveWeapon():GetClass() == "3dmg"          or 
		   ply:GetActiveWeapon():GetClass() == "titan"         or
		   ply:GetActiveWeapon():GetClass() == "cannon"        then
		    return false
	    end
    end
end)

hook.Add( "PlayerShouldTakeDamage", "GiantTakeDamage", 
function ( victim, attacker )
    if ( cvars.Bool( "sbox_godmode", false ) ) then return false end
	if not IsValid( victim:GetActiveWeapon() ) then return true end
	if victim:GetStepSize() == 170 then 
	    if attacker:IsNPC() then return false end
	    if not attacker:IsPlayer() then return false end
		if not IsValid( attacker:GetActiveWeapon() ) then return false end
		if attacker:GetActiveWeapon():GetClass() == "3dmg" 
		or attacker:GetActiveWeapon():GetClass() == "3dmg_expert"
        or attacker:GetActiveWeapon():GetClass() == "cannon" then
			return true
		else
			return false
		end
	else
	    return true
	end
	return true
end)

hook.Add("ScalePlayerDamage","GiantScaleDamage",
function ( ply, hitgroup, dmginfo )
    local owner = dmginfo:GetAttacker()
	
	if owner:IsPlayer() then 
	    if not IsValid( owner:GetActiveWeapon() ) then 
		    return 
		end 
	else
	    return
	end
	if owner:GetActiveWeapon():GetClass() == "3dmg" or 
	   owner:GetActiveWeapon():GetClass() == "3dmg_expert" then
        if ply:GetStepSize() == 170 then
	        if ( hitgroup == 2 or hitgroup == 1 ) then
		        dmginfo:ScaleDamage( 10000 )
		    else
		        dmginfo:SetDamage( 0 )
	        end
	    end 
	elseif owner:GetActiveWeapon():GetClass() == "cannon" then
        if ply:GetStepSize() == 170 then
		    if hitgroup == 1 then
			    ply:Freeze( true )
				ply:SetColor( Color( 0, 0, 0 ) )
				timer.Simple( 2.5, function() 
				    if not ply:Alive() then return end
				    ply:Freeze( false )
				    ply:SetColor( Color( 255, 255, 255 ) )
				end)
			elseif hitgroup == 6 or hitgroup == 7 then
		        ply:SetWalkSpeed( 200 )
		        ply:SetRunSpeed( 400 )
				ply:SetColor( Color( 0, 0, 255 ) )
				timer.Simple( 2.5, function() 
				    if not ply:Alive() then return end
					ply:SetWalkSpeed( 400 )
					ply:SetRunSpeed( 800 )
				    ply:SetColor( Color( 255, 255, 255 ) )
				end)
			elseif hitgroup == 2 then
			    local hitpos = ply:GetPos()
				ply:SetColor( Color( 255, 0, 0 ) )
				ply:SetWalkSpeed( 1 )
				ply:SetRunSpeed( 1 )
				timer.Simple( 2.5, function() 
				    if not ply:Alive() then return end
				    ply:SetColor( Color( 255, 255, 255 ) )
					ply:SetWalkSpeed( 400 )
					ply:SetRunSpeed( 800 )
				end)
			end
	        dmginfo:SetDamage( 0 )
		else
	        dmginfo:SetDamage( 0 )
		end
	else
	    if owner:IsNPC() then
		    if ply:GetStepSize() == 170 then
	            dmginfo:SetDamage( 0 )
			end
		end
	end
end)