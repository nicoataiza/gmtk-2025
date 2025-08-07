pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--action hero: the game the demo
--nic
poke(0x5f5c,255) --single press
--get original tiles
function save_original_map()
  local original_tiles = {}
  for y=0,31 do          -- map rows
    original_tiles[y] = {}
    for x=0,127 do       -- map columns
      -- mget returns the tile id assigned to this cell:contentreference[oaicite:1]{index=1}
      original_tiles[y][x] = mget(x, y)
    end
  end
  return original_tiles
end

function restore_map(saved_map)
  for y=0,31 do
    for x=0,127 do
      mset(x, y, saved_map[y][x])   -- write the original tile id back into the map
    end
  end
end
title_screen = true
flash_timer = 0
flash_state = false
confirming = false
confirm_timer = 0
og=save_original_map()
function _init()
 --points
 points=0
 -- countdown timer (in frames); 60 seconds * 30 fps = 1800 frames
 shake=4
 --bomb
 bomb_prev=-1
 bomb_map=true
 bomb_pos={
		{24,32},
		{80,24},
		{184,24},
		{144,48},
		{64,80},
		{144,104},
		{232,96},
		{232,40}
	}
	needed=1
 --game dimensions
 map_floor=112
 map_xright=248
 map_xleft=8
 map_ceil=8
 
 cam_x=0	
 game_over=false
 --obstacles
 spring_boost=4
 --edit_map
	names={"spike","spring","ice","fire","spike","fire"}
	cam_x_e, cam_y_e = 0, 0			
 done_editing=false
 ctr=1
 test=0
 high_score=0
 display=30
	selected_sprite=flr(rnd(5))+32
	restore_map(og)
	new_run()	
	bomb_spawn()

end



function _update()
	cls()
	if title_screen then
		music(-1)
	 -- advance flash timer (change speed by altering the modulus)
	 flash_timer = (flash_timer + 1) % 60
	 if flash_timer % 15 == 0 then
	  flash_state = not flash_state
	 end
	
	 -- check if both x (button 5) and c (button 4) are pressed
	 if btn(5) and btn(4) then
	  if not confirming then
	   confirming = true
	   confirm_timer = 30
	   sfx(5)  -- number of frames to keep flashing after keys pressed
	  end
	  
	 end
	
	 -- count down confirm timer and start game when done
	 if confirming then
	  confirm_timer -= 1
	  if confirm_timer <= 0 then
	   title_screen = false
	   confirming = false
	   _init() 
	   
	  end
	 end
	
	 return 
	end
	if curr==needed then
			--trigger edit screen
			edit_screen=true
	end
	if selected_sprite == -1 then
		selected_sprite=flr(rnd(5))+32
	end
	display-=1
	if edit_screen then
		map_editor_update()
		timer_frames+=1
	elseif game_over then
		end_game()
		if btnp(❎) then _init() end
	else --platformer
		--camera
		cam_x=player.x-64+(player.w/2)
		if cam_x<map_xleft-8 then
			cam_x=map_xleft-8
		end
		if cam_x>map_xright-120 then
			cam_x=map_xright-120
		end
		camera(cam_x,0)
  timer_frames = timer_frames - 1
  -- when time runs out, end the game
  if timer_frames <= 0 then
    timer_frames = 0
    game_over = true
  end
		player_movement()
	end
end

function _draw()

	if title_screen then
  cls()

  -- choose colours for flashing: swap between dark and light
  local title_col  = flash_state and 7 or 6
  local prompt_col = flash_state and 10 or 1

  -- draw the title centered on screen
  print("action hero scene", 32, 50, title_col)
  print("bomb defusal",      42, 60, title_col)

  -- draw the prompt or confirmation
  if confirming then
   print("break a leg!", 44, 80, prompt_col)
  else
   print("press x and c to start", 24, 80, prompt_col)
  end
  return  -- skip normal game draw while on title screen
 end
	
 --edit_screen mode
 if edit_screen then
  map_editor_draw()
	else
	 map(0,0)
 	draw_bomb(bomb_x, bomb_y) 
  draw_player()
 end
 if not(game_over)
 and not edit_screen
 then
 	--hud
 	print("points: "..points, cam_x+10,20,7)
 	print("scene-time:"..flr(timer_frames/30)+1,cam_x+70,20,7)
		print("bombs left:"..needed-curr,cam_x+10,29,7) 
 end
	if game_over then
		music(-1)
	 end_game()
		high_score=max(high_score,points)	
 end
end

function end_game()
 cls()  -- clear screen
 camera(0,0)
 -- calculate center positions
 local center_y = 64  -- middle of 128px screen
 
 -- print the messages
 print_centered("and that's a wrap", center_y - 15, 7)  -- white text
 print_centered("total action points = "..points, center_y - 3, 7)
 print_centered("press x to retry", center_y + 15, 7)
 print_centered("high score: "..high_score,center_y+6,7)  
end
-->8
--movement--
function player_movement()
	
	lx=player.x --last x pos
	ly=player.y --last y pos
	--movement--
 player.dy+=gravity
 player.dx*=friction
	
	--controls
	if not(btn(0) or btn(1)) 
	and player.landed 
	and not(collide_map(player,"down",4))
	then player.dx=0 end
	
 if (btn(0))
 and not(collide_map(player,"left",1))
 then 
 		player.dx-=player.acc
 		player.flipped=true 
 end -- left
 if (btn(1)) 
 and not(collide_map(player,"right",1))
 then 
 		player.dx+=player.acc
 		player.flipped=false 
 end -- right
 
 --jump
 if (btnp(5)) and player.double_jump>=2 then
 			sfx(4)
 			player.dy=0
 			player.dy-=player.boost
 			player.landed=false
 			player.double_jump-=1
 			player.jump_hold_duration = 1 -- start tracking hold duration
	elseif (btnp(5)) and player.double_jump==1 then
				sfx(4)
				player.dy=0
				player.dy-=player.boost
				player.double_jump-= 1
				player.jump_hold_duration = 1
 elseif (btn(5))
 and player.jump_hold_duration > 0 
 and player.jump_hold_duration < player.max_jump_hold then
     -- continue applying upward force while button is held, up to max_jump_hold
     player.dy -= (player.boost / (player.boost*2)) -- apply a fraction of the boost over time
     player.jump_hold_duration += 1
 else
     -- reset hold duration when button is released or max hold time is reached
     player.jump_hold_duration = 0
 end

 

	
	--limit left/right speed
 player.dx=mid(-player.max_dx,player.dx,player.max_dx)
 --limit fall speed
 if (player.dy>0) then
     player.dy=mid(-player.max_dy,player.dy,player.max_dy)
 end
	
 --apply dx and dy to player position
 player.x+=player.dx
 player.y+=player.dy
	bomb_collect()
	check_map_collision()
	-- change this to when he lands
	if (player.landed) then player.double_jump=2 end

	player_update()
	
end
-->8
--collision--
function collide_hazard(obj,aim,flag)
 --obj = table needs x,y,w,h
 --aim = left,right,up,down

 local x=obj.x  local y=obj.y
 local w=obj.w  local h=obj.h

 local x1=0	 local y1=0
 local x2=0  local y2=0

 if aim=="left" then
   x1=x+1    y1=y
   x2=x+1    y2=y+h-1

 elseif aim=="right" then
   x1=x+w-1  y1=y
   x2=x+w-1  y2=y+h-1

 elseif aim=="up" then
   x1=x+2    y1=y
   x2=x+w-3  y2=y

 elseif aim=="down" then
   x1=x+2      y1=y+h
   x2=x+w-3    y2=y+h
 end

 --pixels to tiles
 x1/=8    y1/=8
 x2/=8    y2/=8

 if fget(mget(x1,y1), flag)
 or fget(mget(x1,y2), flag)
 or fget(mget(x2,y1), flag)
 or fget(mget(x2,y2), flag) then
   return true
 else
   return false
 end
end
function collide_map(obj,aim,flag)
 --obj = table needs x,y,w,h
 --aim = left,right,up,down

 local x=obj.x  local y=obj.y
 local w=obj.w  local h=obj.h

 local x1=0	 local y1=0
 local x2=0  local y2=0

 if aim=="left" then
   x1=x-1    y1=y
   x2=x    y2=y+h-1

 elseif aim=="right" then
   x1=x+w  y1=y
   x2=x+w  y2=y+h-1

 elseif aim=="up" then
   x1=x+1    y1=y-1
   x2=x+w-2  y2=y

 elseif aim=="down" then
   x1=x+2      y1=y+h
   x2=x+w-3    y2=y+h
 end

 --pixels to tiles
 x1/=8    y1/=8
 x2/=8    y2/=8

 if fget(mget(x1,y1), flag)
 or fget(mget(x1,y2), flag)
 or fget(mget(x2,y1), flag)
 or fget(mget(x2,y2), flag) then
   return true
 else
   return false
 end
end
function check_map_collision()
  --check collision up and down
  if player.dy>0 then
    player.falling=true
    player.landed=false
    player.jumping=false
				--player.y-=((player.y+player.h+1)%8)-1
    if collide_map(player,"down",0) then
      player.landed=true
      player.falling=false
      player.dy=0
      player.y-=((player.y+player.h+1)%8)-1
    end
  elseif player.dy<0 then
    player.jumping=true
    if collide_map(player,"up",1) then
      player.dy=0
      player.y=ly-0.5
    end
  end

  --check collision left and right
  if player.dx<0 then
    if collide_map(player,"left",1) then
      player.dx=0
    end
  elseif player.dx>0 then
    if collide_map(player,"right",1) then
      player.dx=0
    end
  end
  
  --spring
		if collide_map(player,"down",5) then
			player.double_jump=1
				player.dy=0
			player.dy-=spring_boost
			sfx(2)
		end
		--ice
		if collide_map(player,"down",4) then
			player.dx*=1.3
		end
		--hazard

		a=collide_hazard(player,"down",3)
		b=collide_hazard(player,"left",3)
		c=collide_hazard(player,"right",3)
		d=collide_hazard(player,"up",3)
		if a or b or c or d then
			--play some animation
			game_over=true
		end
end
-->8
--drawing

function draw_player()
	if player.double_jump==0 then
		-- in air - use jumping sprite
		spr(4,player.x,player.y,1,1,player.flipped)
	else
		-- on ground - check if moving for walk cycle
		if abs(player.dx) > 0.2 and player.landed then
			-- walking - animate between sprites 2 and 3
			local walk_frame = flr(curr_tick / 8) % 2
			if walk_frame == 0 then
				spr(2,player.x,player.y,1,1,player.flipped)
			else
				spr(3,player.x,player.y,1,1,player.flipped)
			end
		else
			-- standing still - use sprite 2 as idle
			spr(1,player.x,player.y,1,1,player.flipped)
		end
	end

end

function draw_bomb(x,y)
	if display>0 then p0("action!",64,64,7) end
	curr_tick+=1
	spr(51+curr_tick%4/2,x,y)
	if (curr_tick >=64) curr_tick=0
end

function print_centered(text, y_pos, color)
    local text_width = #text * 4  -- each character is 4 pixels wide
    local x_pos = (128 - text_width) / 2
    print(text, x_pos, y_pos, color)
end

function doshake()
 -- this function does the
 -- shaking
 -- first we generate two
 -- random numbers between
 -- -16 and +16
 local shakex=16-rnd(32)
 local shakey=16-rnd(32)

 -- then we apply the shake
 -- strength
 shakex*=shake
 shakey*=shake
 
 -- then we move the camera
 -- this means that everything
 -- you draw on the screen
 -- afterwards will be shifted
 -- by that many pixels
 camera(shakex,shakey)
 
 -- finally, fade out the shake
 -- reset to 0 when very low
 shake = shake*0.95
 if (shake<0.05) shake=0
end
-->8
--update
function player_update()
	--limit player to map
	--if player.x<map_start
	if player.x<map_xleft then
		player.x=map_xleft-1
	end
	if player.x>map_xright-player.w then
		player.x=map_xright-player.w+1
	end
end
-->8
--bombs
function bomb_spawn()
	local r=flr(rnd(8))
	while (r==prev) r=flr(rnd(8))
	prev=r
	bomb_x=bomb_pos[r+1][1]
	bomb_y=bomb_pos[r+1][2]
	bomb_collected=false
end

function bomb_collect()
	lx=player.x
	ly=player.y
	if abs(player.x - bomb_x) <= 8 
	and abs(player.y - bomb_y) <= 8
	and not(bomb_collected) 
	then
		bomb_collected=true
		curr+=1
		points+=5
		sfx(0)
		--if curr==needed then
			--trigger edit screen
			--edit_screen=true 
		--end
		bomb_spawn()
	end
end
-->8
--new run
function new_run()
	  	player={
        x=32,
        y=60,
        w=8,
        h=8,
        dx=0,
        dy=0,
        max_dx=2,
        max_dy=3,
        acc=0.5,
        boost=2,
        falling=true,
        landed=false,
        jumping=false,
        double_jump=2,
        jump_hold_duration=0,
        max_jump_hold=3,
        flipped=false,
        cm=true,
        cw=true
    }
				aim="right"
    gravity=0.3
    friction=0.79
    curr_tick=0
    timer_frames = 60 * 30
  		curr=0
  		cant_move=0.2*30
  		action=0
  		---
  		selected_sprite=-1
  		cut=15
  		pause=false
end
-->8
-- editable map region in pixel coordinates
region_x0, region_y0 = 0, 0
region_w,  region_h  = 384, 384

-- camera starts at the regions top-left
draw_error=false


function paint_selected_sprite()
 -- compute the tile under the crosshair (centre of screen)
 local tile_x = flr((cam_x_e + 64) / 8)
 local tile_y = flr((cam_y_e + 64) / 8)
 -- write this sprite index into the map cell:contentreference[oaicite:0]{index=0}
 if fget(mget(tile_x, tile_y),7) then
	 mset(tile_x, tile_y, selected_sprite)
	 selected_sprite=flr(rnd(5))+32
	 draw_error=false
	 ctr+=1
	 sfx(1)
	else
		draw_error=true
	end
end

function map_editor_update()
		if ctr%4==0 then
			ctr+=1 
			done_editing=true
			edit_screen=false
			display=30
			needed+=1
			new_run()
			cam_x_e=0
			cam_y_e=0
		end
		if (cut<0) then
			-- scroll the camera
		 if btn(0) then
		 	cam_x_e-=0.000001
		 	cam_x_e = max(cam_x_e - 8, region_x0-47) 
		 end
		 if btn(1) then
		 	cam_x_e+=0.000001
		 	if cam_x_e+8<164 then
		 	end
		 	cam_x_e=min(cam_x_e+8,170) 
		 end
		 if btn(2) then
		 	cam_y_e-=0.000001
		 	if cam_y_e>-26 then 
		 	end
		 	cam_y_e = max(cam_y_e - 8, -47) 
		 end
		 if btn(3) then
		 	cam_y_e+=0.000001
		 	cam_y_e=min(cam_y_e + 8, 42) 
		 end
		 
		 if btnp(5) then 
		 	paint_selected_sprite() 
		 end
	else cut-=1 end
end

-- call this in your _draw()
function map_editor_draw()
  -- draw the map using the camera
  camera(cam_x_e,cam_y_e)
  map()
		----rectangle
		-- find the tile under the crosshair (centre of screen)
  local tile_x = flr((cam_x_e + 64) / 8)
  local tile_y = flr((cam_y_e + 64) / 8)
		if cut >= 0 then
			p0("cut!!!",60,50,7)
		end
		p0("this could use more action...",cam_x_e+10,cam_y_e+100,7)
		if draw_error then
			map()
			p0("this could use more action...",cam_x_e+10,cam_y_e+100,7)
			draw_error=false
			sfx(3)
		end
  -- convert tile indices back to pixel coordinates and snap the rectangle
  local x0 = tile_x * 8
  local y0 = tile_y * 8
  rect(x0, y0, x0 + 7, y0 + 7, 8)
  if selected_sprite then
   spr(selected_sprite, cam_x_e+16, cam_y_e+16)
   rect(cam_x_e+16,cam_y_e+16,cam_x_e+16+7,cam_y_e+16+7, 8)
  	print("current tile: "..names[selected_sprite-32+1],cam_x_e+25,cam_y_e+16,7)
  	print("press x to place tile", cam_x_e+25,cam_y_e+23,7) 
  else
   print("no sprite selected", 0, 0, 7)
  end
end
-->8
function p0(t,x,y,c)
	?"\^i"..t,x,y,c
	?t,x,y,0
end


__gfx__
00000000055555500555555005555550059999900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000005cccccc55cccccc55cccccc55c9cccc50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
007007005cfffff55cfffff55cfffff55c9ffff50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000770005f9799755f9799755f9799755fffbfb50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000770005f99f9955f99f9955f99f9955ffffff50000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700058777500587775005877750058777000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000058777505817775005877750585777100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000005101500000015000511500000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
d55555555555555d55555555d555555d000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
55111155561111655611116556111665000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
51611615516115155161161551611615000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
51165115511561155115611551156115000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
51116115511611155116511551165115000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
51511615515116155161161556611515000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
56111155561111655611116556111165000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
55555555555555555555555555555555000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
6dd66dd6d444444dd777777dddd88dd86dd66dd6ddd88dd8dddddddddddddddd8ddddddd00000000000000000000000000000000000000000000000000000000
d655556d4444444477ccc777dd898dddd655556ddd898ddddddddddddddddddddddd88dd00000000000000000000000000000000000000000000000000000000
d555555dd55dd55d77cc7cc7d889988dd555555dd889988ddddddddddddddddd8d8888dd00000000000000000000000000000000000000000000000000000000
6556655655dddd557cccccc78899a98d655665568899a98ddddddddddddddddd8888998d00000000000000000000000000000000000000000000000000000000
6556655655dddd557ccc7cc78a9aa998655665568a9aa998d444444dd444444d88899a8d00000000000000000000000000000000000000000000000000000000
d555555dd55dd55d77ccccc78aaaaa98d555555d8aaaaa9844444444444444448899aa9d00000000000000000000000000000000000000000000000000000000
d655556d44444444777ccc7788aaaa8dd655556d88aaaa8d4444444444444444899aaaa800000000000000000000000000000000000000000000000000000000
6dd66dd6444444447777777ddd8aa8dd6dd66dd6dd8aa8dd44444444444444448aaaaa8800000000000000000000000000000000000000000000000000000000
66666666ddddddddddd5dddd9d444dddad444ddd55566655ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666699988999ddd5d5dd844111dd944111dd58855885ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666699988999ddd5dddddd11711ddd11711d58888885ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666698888889ddd5dddd511117115111171165888856ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666699888899ddd5dddd511111715111117165888856ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666699988999ddd5d5dd511111115111111158888885ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
6666666699999999ddd5ddddd511111dd511111d58855885ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
66666666ddd99dddddd5dddddd5111dddd5111dd55566555ddd5dddddddddddd0000000000000000000000000000000000000000000000000000000000000000
__label__
55555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555
55566655555666555556665555566655555666555556665555566655555666555556665555566655555666555556665555566655555666555556665555566655
55656656556566565565665655656656556566565565665655656656556566565565665655656656556566565565665655656656556566565565665655656656
55665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566
55665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566
55556656555566565555665655556656555566565555665655556656555566565555665655556656555566565555665655556656555566565555665655556656
55566665555666655556666555566665555666655556666555566665555666655556666555566665555666655556666555566665555666655556666555566665
55555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddd55566655dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5556665
ddddddddddddddddd58855885dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5885588
ddddddddddddddddd58888885dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5888888
ddddddddddddddddd65888856dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd6588885
ddddddddddddddddd65888856dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd6588885
ddddddddddddddddd58888885dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5888888
ddddddddddddddddd58855885dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5885588
ddddddddddddddddd55566555dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5556655
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddd55555555555555dddddddddddddddddddddddddddddddddddddddddddddddddd555555
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5566665555666655dddddddddddddddddddddddddddddddddddddddddddddddd5566665
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5656656556566565dddddddddddddddddddddddddddddddddddddddddddddddd5656656
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5665566556655665dddddddddddddddddddddddddddddddddddddddddddddddd5665566
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5666566556656665dddddddddddddddddddddddddddddddddddddddddddddddd5666566
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5556656555566565dddddddddddddddddddddddddddddddddddddddddddddddd5556656
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5566665555666655dddddddddddddddddddddddddddddddddddddddddddddddd5566665
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5555555555555555dddddddddddddddddddddddddddddddddddddddddddddddd5555555
ddddddddd5555555d5555555ddddddddddddddddddddddddddddddddd5555555d5555555dddddddddddddddddddddddddddddddddddddddddd55555555555555
ddddddddd5566665555666655dddddddddddddddddddddddddddddddd5566665555666655dddddddddddddddddddddddddddddddddddddddd556666555566655
ddddddddd5656656556566565dddddddddddddddddddddddddddddddd5656656556566565dddddddddddddddddddddddddddddddddddddddd565665655656656
ddddddddd5665566556655665dddddddddddddddddddddddddddddddd5665566556655665dddddddddddddddddddddddddddddddddddddddd566556655665566
ddddddddd5665666556656665dddddddddddddddddddddddddddddddd5665666556656665dddddddddddddddddddddddddddddddddddddddd566656655665566
ddddddddd5556656555566565dddddddddddddddddddddddddddddddd5556656555566565dddddddddddddddddddddddddddddddddddddddd555665655556656
ddddddddd5566665555666655dddddddddddddddddddddddddddddddd5566665555666655dddddddddddddddddddddddddddddddddddddddd556666555566665
ddddddddd5555555555555555dddddddddddddddddddddddddddddddd5555555555555555dddddddddddddddddddddddddddddddddddddddd555555555555555
ddddddddd5555555d5555555d5555555ddddddddddddddddddddddddddddddddddddddddddddddddd55566655ddddddddddddddddd5555555555555555555555
ddddddddd556666555566665555666655dddddddddddddddddddddddddddddddddddddddddddddddd58855885dddddddddddddddd55666655556665555566655
ddddddddd565665655656656556566565dddddddddddddddddddddddddddddddddddddddddddddddd58888885dddddddddddddddd56566565565665655656656
ddddddddd566556655665566556655665dddddddddddddddddddddddddddddddddddddddddddddddd65888856dddddddddddddddd56655665566556655665566
ddddddddd566566655665666556656665dddddddddddddddddddddddddddddddddddddddddddddddd65888856dddddddddddddddd56665665566556655665566
ddddddddd555665655556656555566565dddddddddddddddddddddddddddddddddddddddddddddddd58888885dddddddddddddddd55566565555665655556656
ddddddddd556666555566665555666655dddddddddddddddddddddddddddddddddddddddddddddddd58855885dddddddddddddddd55666655556666555566665
ddddddddd555555555555555555555555dddddddddddddddddddddddddddddddddddddddddddddddd55566555dddddddddddddddd55555555555555555555555
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5555555555555555555555555555555d555555dddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5566665555666555556665555566655555666555ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5656656556566565565665655656656556566565ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5665566556655665566556655665566556655665ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5666566556655665566556655665566556655665ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5556656555566565555665655556656555566565ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5566665555666655556666555566665555666655ddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5555555555555555555555555555555555555555ddddddddddddddddddddddddddddddd
d55566655ddddddddddddddddd555555ddddddddddddddddddddddddd5555555555555555555555555555555555555555d555555dddddddddddddddddddddddd
d58855885dddddddddddddddd55666555dddddddddddddddddddddddd556665555566655555666555556665555566655555666555ddddddddddddddddddddddd
d58888885dddddddddddddddd56566565dddddddddddddddddddddddd565665655656656556566565565665655656656556566565ddddddddddddddddddddddd
d65888856dddddddddddddddd56655665dddddddddddddddddddddddd566556655665566556655665566556655665566556655665ddddddddddddddddddddddd
d65888856dddddddddddddddd56655665dddddddddddddddddddddddd566556655665566556655665566556655665566556655665ddddddddddddddddddddddd
d58888885dddddddddddddddd55566565dddddddddddddddddddddddd555665655556656555566565555665655556656555566565ddddddddddddddddddddddd
d58855885dddddddddddddddd55666655dddddddddddddddddddddddd556666555566665555666655556666555566665555666655ddddddddddddddddddddddd
d55566555dddddddddddddddd55555555dddddddddddddddddddddddd555555555555555555555555555555555555555555555555ddddddddddddddddddddddd
dddddddddd55555555555555555555555ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd556666555566655555666555ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd565665655656656556566565ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd566556655665566556655665ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd566656655665566556655665ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd555665655556656555566565ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd556666555566665555666655ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddd555555555555555555555555ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
555555555555555555555555555555555ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
555666555556665555566655555666555ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
556566565565665655656656556566565ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
556655665566556655665566556655665ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
33365336333633663336533655665566333ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
353536365355363653553656333566563d3ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
333636355356363553563335555666653d3ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
355535355355353553555535333555553d3ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
3ddd33dd333d3d3dd3dd33dddddddddd333dddddddddddddddddddddddddddddddddddddddddddddd55566655ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd58855885ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd58888885ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd65888856ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd65888856ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd58888885ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd58855885ddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd55566555ddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd555555dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5cccccc3ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5cfffff3ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5f979973ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd5f99f993ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd584445dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd584445dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd51d1ddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
55555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555
55566655555666555556665555566655555666555556665555566655555666555556665555566655555666555556665555566655555666555556665555566655
55656656556566565565665655656656556566565565665655656656556566565565665655656656556566565565665655656656556566565565665655656656
55665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566
55665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566556655665566
55556656555566565555665655556656555566565555665655556656555566565555665655556656555566565555665655556656555566565555665655556656
55566665555666655556666555566665555666655556666555566665555666655556666555566665555666655556666555566665555666655556666555566665
55555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555

__gff__
0000000000000000000000000000000003030303000000000000000000000000082213080808202008000000000000000000800404400080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
1212121212121212121212121212121212121212121212121212121212121212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323232323232323232323232323232323232323232323232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323232323232323232323232323232323232323232323232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323232323232323235323232323232323232323232353232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323532323232323232323232321011323232323232323232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323232323232321011323232321111323232323210121232323232353212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232321132323232321112113232323636323532321012121211323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232321136323232323636363232323232323232323636363636323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232101136323232323232323232323232323232323232323232323232123212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232111136323232323232323232323212121213323232323232323212123212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232111136323232353232323232321212121212133232323232323236363212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232121236323232323232323232323636363636363232323232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232363636323210121212123232323232323232323232321010103232353212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232363636323236363636363232323232323532323232323636363232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1232323231323232323232323232323232323232323232323232323232323212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1212121212121212121212121212121212121212121212121212121212121212000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
000500000e250002001a250222502925002200002000020002200082000d2001c2002020022200232000f200212001c200112060020600205032051620006200092000c200122000020000200002000020000200
00040000000002505012050010500000000000000000a000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300001f550115500b550085500755005550075500c550005003350031500005002f500005002b5002850024500165000f5000b5000f5001650000500005000050000500005000050000500005000050000500
000300000545004450044502640004450044500445025400214001d40000400004000040000400004000040000400004000040000400004000040000400004000040000400004000040000400004000040000400
000300002106021060210602106021060210602106021060210602206025060280602d0602f0602f0600000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000b1661516622160081050b105191000b105191050a1051a1051a1061a1061a1001a1002a1002c10636106281061e105301052d10529106251002b1003010000100001000010000100001000010000100
000e000000000000000d1600d16000000000000d1600d16000000000000d1600000000000000000d1600000000000000000b1600b16000000000000b1600b16000000000000b1600000000000000000b16000000
000e000019060000001b060000001c06000000000000000000000000001c060000000000000000000000000019060000001b060000001c0600000000000000000000000000210600000000000000002006000000
000e00002576025760257602576025760257602576025760257602576025760257602576025760257600000020760207602076020760207602076020760207602076020760207602076020760207602076000000
000e1f000000000000091600916000000000000916009160000000000009160000000000000000091600000000000000000616006160000000000006160061600000000000061600000000000000000616001400
000e1e0019060000001b060000001c06000000000000000000000000001c060000000000000000000000000019060000001b060000001c0600000000000000001b060000000000000000000001b0600140001400
000e1f002176021760217602176021760217602176021760217602176021760217602176021760217600000020760207602076020760207602076020760000002376023760237602376023760237602376001400
000f00001c7601c7601c7601c7601c7601c7601e760000001f7601f7601f7601f7601f7601f76000000000001a7601a7601a7601a7601a7601a7601c760000001776017760177601776017760000000000000000
000f00001716000000000000000010160000000000000000171600000000000000001016000000171600000017160000000000000000171600000000000000001716000000000000000017160000001716000000
000f00001026200000000000000017262000000000000000102620000000000000001726200000102620000010262000000000000000102620000000000000001026200000000000000010262000001026200000
000f1e001c7601c7601c7601c7601c7601c7601e760000001f7601f7601f7601f7601f7601f760000000000023760237602376023760237602376024760000002376023760237602376023760237600140001400
000f1f00131600000000000000000c160000000000000000131600000000000000000c16000000131600000010160000000000000000101600000000000000001016000000000000000010160000001016001400
000f1f000c262000000000000000132620000000000000000c26200000000000000013262000000c2620000009262000000000000000092620000000000000000926200000000000000009262000000926201400
000e00001016010160041600416010160101600416004160101601016004160041601016010160041600416010160101600416004160101601016004160041601016010160041600416010160101600416004160
040e00002c5612c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5612c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c5602c560
000e00002076020760000000000020720207202276022760237602376022720227202372023720000000000028720287202376023760277202772023720237200000000000237202372000000000002372023720
000e00000000000000000000000000000000000000000000000000000000000000002876028760000000000027760277600000000000000000000023760237600000000000237602376000000000002276022760
000e00001416014160081600816014160141600816008160141601416008160081601416014160081600816014160141600816008160141601416008160081601416014160081600816014160141600816008160
040e00003356133560335603356033560335603356033560335603356033560335603356033560335603356033561335603356033560335603356033560335603356033560335603356033560335603356033560
000e0000237602376022720227202372023720257602576027760277602572025720277202772027760277602a7202a7202772027720000000000027720277202576025760277202772025720257202772000000
000e00000000000000000000000000000000000000000000000000000000000000002a7602a760000000000000000000002776027760000000000027760277600000000000277602776025760257602776027760
000e03002572025720277200140001400014000140001400014000140001400014000140001400014000140001400014000140001400014000140001400014000140001400014000140001400014000140001400
080e00002b76000000000000000000000000002a760000002b7002b760000000000000000000001e760000002b760000001e760000002b7600000021760000002f7600000000000000002b7602b7602b76000000
000e00001f06000000000000000000000000001e060000001f0001f060000000000000000000002a060000001f060000002a060000001f060000002d06000000230600000000000000001f0601f0601f06000000
000e0000041500000010150000001c150000001015000000041000415010150000001c150000001015000000041500000010150000001c150000001015000000041500000010150000001c150000001015000000
040e00001c5621c5601c5601c560000000000000000000001f5001f5601f5601f560000000000000000000001e5621e5601e5601e560000000000000000000001a5621a5601a5601a56000000000001a5621a560
080e1f00247600000000000000000000000000177600000018760000000000000000000000000017760000001876000000177600000018760000001a760000002876000000000000000026760267602676001400
000e1f001806000000000000000000000000002306000000240600000000000000000000000000230600000024060000002306000000240600000026060000001c0600000000000000001a0601a0601a06001400
000e1f0000150000000c1500000018150000000c1500000000150000000c1500000018150000000c1500000000150000000c1500000018150000000c1500000000150000000c1500000018150000000c15001400
040e1c001c5621c5601c5601c560000000000000000000001f5621f5601f5601f560000000000000000000001e5621e5601e5601e56000000000001e5621e5602156221560215602156001400014000140001400
000e000000000000000c1600000000000000000c1600000000000000000c1600000000000000000c1600000000000000000816000000000000000008160000000000000000081600000000000000000816000000
000e000000000000000000000000000000000000000000000000000000000000000000000000000000000000185641856000000000001a5641a56000000000001b5641b56000000000001d5641d5600000000000
000e000018760187601f7601f76018760187601f7601f76018760187601f7601f76018760187601f7601f76020760207601876018760147601476011760117600c7600c760000000000000000000000000000000
000e000000000000000a1600000000000000000a1600000000000000000a1600000000000000000a1600000000000000000716000000000000000007160000000000000000071600000000000000000716000000
000e0000000000000000000000000000000000000000000000000000000000000000000000000000000000001b5641b56000000000001a5641a56000000000001656416560000000000013564135600000000000
000e000016760167601d7601d76016760167601d7601d76016760167601d7601d76016760167601d7601d7601f7601f7601b7601b76016760167601a7601a7601876018760000000000000000000000000000000
000e1f0000000000000a1600000000000000000a1600000000000000000a1600000000000000000a1600000000000000000716000000000000000007160000000000000000071600000000000000000716001400
000e1e00000000000000000000000000000000000000000000000000000000000000000000000000000000001b5641b56000000000001a5641a56000000000001656416560000000000013564135600140001400
000e1a0016760167601d7601d76016760167601d7601d76016760167601d7601d76016760167601d7601d7601f7601f7601b7601b76016760167601a7601a7601876018760014000140001400014000140001400
040e00000c0640c0600c0540c0640c0600c0640c0540c0640c0640c0640c0640c0600d0640d0600c0640c0600a0640a0600a0540a0640a0600a0640a0540a0640a0640a0640a0640a0600a0640a0600a0640a060
180e00001b76000000000001b76000000000001b76000000000001f7600000000000000001b76000000000001a76000000000001a76000000000001a76000000000001f760000000000000000000000000000000
040e00000f0640f0600f0540f0640f0600f0640f0540f0640f0640f0640f0640f06011064110600f0640f06013064130601305413064130601306413054130640f0640f0640f0640f0600f0640f0600f0640f060
180e00001f76000000000001f76000000000001f7600000000000227600000000000000001f76000000000001b76000000000001b76000000000001b76000000000001f760000000000000000000000000000000
040e00000f0640f0600f0540f0640f0600f0640f0540f0640f0640f0640f0640f06011064110600f0640f06008064080600805408064080600806408054080640806408064080640806008064080600806408060
180e00001f76000000000001f76000000000001f7600000000000227600000000000000001f76000000000001876000000000001876000000000001876000000000001b7601b7611b7611b7611b7600000000000
180e1e001f76000000000001f76000000000001f7600000000000227600000000000000001f76000000000001876000000000001876000000000001876000000000001b7601b7611b7611b7611b7600140001400
001200000706000000130600000007060000001306000000070600000013060000000706000000130600000007060000001306000000070600000013060000000706000000130600000007060000001306000000
001200001c7601c7600000000000197601976000000000001576015760000000000013760137601c7601c76000000000001c7601c7601c7601c7601c7601c760000000000000000000001c7601c7601e7601e760
0012000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e06000000
001200001c7601c7601a7601a7601976019760157601576012760127601a7601a76000000000001a7601a7601a7601a7601a7601a760000000000000000000000000000000000000000000000000000000000000
00120000175101751017510175101751017510175101751017510175101751017510175101751017510000001e5101e5101e5101e5101e5101e5101e5101e5101e5101e5101e5101e5101e5101e5101e51000000
00121f00125101251012510125101251012510125101251012510125101251012510125101251012510000001a5101a5101a5101a5101a5101a5101a5101a5101a5101a5101a5101a5101a5101a5101a51001400
00121f0002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e0600000002060000000e06001400
001214001c7601c7601a7601a7601976019760157601576012760127601a7601a76000000000001a7601a7601a7601a7601a7601a760014000140001400014000140001400014000140001400014000140001400
000e00000c1600000018160000000c1600000018160000000c1600000018160000000c16000000181600000008160000001416000000081600000014160000000816000000141600000008160000001416000000
080e00001f76000000000001f7600000000000000000000000000000001f7500000020760000001f760000001d76000000000001d7600000000000000000000000000000001d750000001f760000001d76000000
000e00000a1600000016160000000a1600000016160000000a1600000016160000000a16000000161600000007160000001316000000071600000013160000000716000000131600000007160000001316000000
080e00001b76000000000001b7600000000000000000000000000000001b750000001d760000001b760000001a76000000000001a7600000000000000000000000000000001a7500000018760000001676000000
0020000018d5000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__music__
01 3b3c4040
00 3d3e4040
00 3b3c4040
04 80804040
01 2c2d4040
00 2e2f4040
00 2c2d4040
00 30314040
00 2c2d4040
00 2e2f4040
00 2c2d4040
02 30324040

