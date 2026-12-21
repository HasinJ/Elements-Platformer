// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information

/// @function setMovingPlatformVariables()
/// @description Initializes variables for moving platform 
function setMovingPlatformVariables(){
	//reset variables
	on_ground = false;
	follow_target = noone;
	y_follow_offset = 0;
	x_follow_offset = 0;
	jump_count = 0;
	is_following = false;
	platform = noone;
	vertical_speed = 0;
	fall_speed = 2;

	walk_speed = 4;
	obj_platform = oWall;
	grav = 0.6;
	pixel_instance = noone;
	
	horizontal_speed = 0;
}

function resetObject()
{
	y = y_start;
	x = x_start;
	image_angle = 0;
	setMovingPlatformVariables();
}