
function print(msg)
{
	show_debug_message(msg);
}

function escReset()
{
	if keyboard_check_pressed(vk_escape)
	{
		print("\n\n\n New Room:");
		room_restart();
	}
	if keyboard_check_pressed(vk_control)
	{
		print("put debugger breakpoint here");
	}
}

function checkXcollision()
{
	//if (place_meeting(x + horizontal_speed, y, obj_platform))
    //{
	//	while (!place_meeting(x + sign(horizontal_speed), y, obj_platform))
	//	{
	//		x += sign(horizontal_speed);
	//	}
	//	horizontal_speed=0;
	//}
	
	

	// Check collision before reaching target
	var inst = instance_place(x + horizontal_speed, y, obj_platform);
    if (inst != noone)
    {
		if (inst.object_index==oWall.object_index || (inst.object_index == oMoveableWall.object_index && inst.is_following == false))
		{
		    while (!place_meeting(x + sign(horizontal_speed), y, inst)) 
			{
		        x += sign(horizontal_speed);
		    }
		    horizontal_speed = 0;
			launch_speed=0;
		}
	}
	
}

function checkOnGround()
{
	on_ground = false;
    platform = noone;

    var inst = instance_place(x, y + 1, obj_platform);
	if (inst != noone)
	{
        on_ground = true;
        platform = inst;
		jump_count=0;
	}
}


function checkYcollision()
{
    // Check collision before reaching target
	var inst = instance_place(x, y + vertical_speed, obj_platform);
    if (inst != noone)
    {
		if (vertical_speed > 0) // Falling
		{
			// Snap to oWall top. Ignores collision for instances following player, to leave collision up to the platform
			if (inst.object_index==oWall.object_index || (inst.object_index == oMoveableWall.object_index && inst.is_following == false)) // 
			{
				y = inst.bbox_top - (bbox_bottom - y); //setting origin to be (bbox_bottom - y = 8) pixels away from platform below
				vertical_speed = 0;
			}
		}
		// Commenting this out for now, need to work out other functions, this kind of gets in the way
		// Hitting ceiling. Ignores collision for instances following
		//else if (vertical_speed < 0)  
		//{ 
		//	 Snap below platform
		//	y = inst.bbox_bottom + (y - bbox_top);
		//	vertical_speed = 0;
		//}
    }
}

function firstJump(plat_inst=noone)
{
	// Tell platform to follow player
	if plat_inst!=noone
	{
		plat_inst.startFollowing(id);
	}
	vertical_speed = lengthdir_y(-jump_speed, image_angle - 90); 
	on_ground = false;
}

function secondJump(plat_inst=noone)
{
	if plat_inst!=noone
	{
		plat_inst.startFalling(vertical_speed);
	}
	vertical_speed   = -lengthdir_y(second_jump_spd, image_angle - 90);
	launch_speed = -lengthdir_x(jump_speed, image_angle - 90);
	on_ground = false; // this is so that for THIS frame, on_ground logic isnt triggering
}

function checkJumping()
{
	if (on_ground && keyboard_check_pressed(vk_up))
	{
	    if (platform != noone && platform.object_index == oMoveableWall.object_index)
	    {	
			platform.jump_count += 1;
			if platform.jump_count == 1 //first jump
			{
				firstJump(platform);
			}
			else if platform.jump_count >= 2
			{
				secondJump(platform);
			} 
	    }

	    else if (platform != noone) //normal jump
	    {
	        // Normal jump from regular platform
	        platform = noone;
			firstJump(platform);
			jump_count=1;
	    }
	}
	
	// NEED TO REMOVE, JUST TESTING PURPOSES
	//else if (jump_count=1 && keyboard_check_pressed(vk_up))
	//{
	//    platform = noone;
	//	secondJump();
	//	jump_count=0;
	//}
}

function checkRotation()
{
	if platform != noone && platform.object_index == oMoveableWall
	{
		var rotat_dir = keyboard_check(ord("A")) - keyboard_check(ord("D"));
		rotation_speed += rotat_dir * base_rotational_speed;
	} 
	else if platform == noone && image_angle != 0
	{
		var difference = angle_difference(0, image_angle); //distance to move to
		rotation_speed += clamp(difference, -5, 5);		   //only move at a max of 5 units
	}
}
	
function main()
{
	escReset();

	//-1 for left, 0 for nothing, 1 for right
	move_dir = keyboard_check(vk_right) - keyboard_check(vk_left);
	if move_dir != 0
	{
		horizontal_speed = move_dir * walk_speed + launch_speed;
		image_xscale = move_dir * abs(image_xscale);   // face the way you move
	}

	launch_speed -= clamp(launch_speed, -launch_friction, launch_friction); //lowers launch speed

	if (vertical_speed < 0)           // upwards motion (lower # means = more float)
	    vertical_speed += grv * 0.7;
	else					       
	    vertical_speed += grv;
	
	// X collision
	checkXcollision();

	// Y collision
	// Vertical speed needs to be applied (NOT Y POS) before collision actually happens, can't be too late colliding
	// 1. Scoot to whatever is next to it
	// 2. Check if on ground after scooting, that way it's more precise to whatever it's scooted to
	// 3. Can now jump after checking on ground and scooted
	// 4. MAY NEED TO ADD FALLING STATE
	checkYcollision();
	checkOnGround();
	checkJumping();
	checkRotation();
	
    // X launching
	// TODO: Terminal velocity   = sliding
	// TODO: move_dir!=0         = gravity like pull to cancel out sliding as a result
	if move_dir == 0
	{
	    if (keyboard_check_released(vk_right) || keyboard_check_released(vk_left) || (on_ground))
		{
			horizontal_speed=0;
		}
	}
	
	// Final frame applications after math is done
	x += horizontal_speed;
	x = round(x);
	y += vertical_speed;
	y = round(y)
	image_angle += rotation_speed;
	rotation_speed=0;
}

main();