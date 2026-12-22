
function print(msg)
{
	show_debug_message($"Instance: {instance_id}\n" + string(msg));
}

function stop()
{
	show_debug_message("pausing");
}



function yCollisionPlatform()
{
	if on_ground
	{
		jump_count=0;
	}
	
	if platform != noone
	{
	    var offset = 0.5; 
	    var ground_top = platform.bbox_top;
	    var my_bottom = bbox_bottom;
	    var horizontal_bounds = bbox_right > platform.bbox_left && bbox_left < platform.bbox_right; //within boundaries of platform
	    var touching_top = my_bottom >= ground_top - offset && my_bottom <= ground_top + offset; 
		
	    if (touching_top)
	    {
	        resetObject();
	    }
	}
}

function checkOnGround()
{      
	on_ground = false;
    platform = noone;

    var inst = instance_place(x, y + 1, obj_platform);
    if (inst!=noone)
    {
		//(copied from playerv3)
		// to stop setting on_ground when my right is equal or greater than platform.left (and vice versa)
		if (bbox_right > inst.bbox_left && bbox_left < inst.bbox_right)
		{
	        on_ground = true;
	        platform = inst;
		}
	}
}

function followEdgeXAxis()
{		
	//might be deprecated, this was for x-following only when the player is moving past edge of platform
	var player_left = follow_target.bbox_left;
	var player_right = follow_target.bbox_right;
	var margin = 0.5; //to offset and trigger action before collision gets tight
	var left_edge = bbox_left + margin;
	var right_edge = bbox_right - margin;
			
	// Player pushing right edge
	if (player_right > right_edge)
	{
		return x + (player_right - right_edge);
	}

	// Player pushing left edge
	else if (player_left < left_edge)
	{
		return x - (left_edge - player_left);
	}
	
	return x;
}

function startFollowing(following_id)
{
	follow_target = following_id;
	y_follow_offset = y - follow_target.bbox_bottom //storing the original gap of the center of the platform relative to player
	x_follow_offset = x - follow_target.x;	//storing original x-gap, player should be greater or equal most of the time
}

function startFalling(player_speed=0)
{
	follow_target = noone;
	if player_speed > 0 && player_speed > fall_speed
	{
		vertical_speed = player_speed + fall_speed; //so that speed is maintained after following
	}
	else
	{
		vertical_speed = fall_speed;
	}
}

function checkLaunch()
{
    var airborne = !is_following && !place_meeting(x, y + 1, oWall);

    // Launch: on the ground, A pressed, player within 2px but not standing on me
    if (!airborne && !is_following && keyboard_check_pressed(ord("A")))
    {
        var p = collision_rectangle(bbox_left - launch_range, bbox_top - launch_range, bbox_right + launch_range, bbox_bottom + launch_range,
                                    oPlayerV3, true, false);
        if (p != noone && p.platform != id)
        {
            vertical_speed = launch_speed;
        }
    }
    // Throw: in the air and not already thrown, S pressed, player holding a direction
    else if (airborne && horizontal_speed == 0 && keyboard_check_pressed(ord("S")))
    {
        horizontal_speed = -sign(oPlayerV3.image_xscale) * throw_speed;
		vertical_speed = 0;
		grav = 0;
    }
}

function main()
{
	checkLaunch();
	
	// following player
	var tolerance = 2; //to continue follow with some slack
	if follow_target != noone
	{
		tolerance = abs(follow_target.vertical_speed) + 2; 
	}
	
	//////// Follow player if attached ////////
	// if it's still above -> && follow_target.bbox_bottom <= bbox_top + tolerance && follow_target.bbox_right > bbox_left && follow_target.bbox_left < bbox_right)
	if (follow_target != noone && instance_exists(follow_target) && follow_target.platform = id)
	{
		is_following = true;
		var attach_dist = (follow_target.sprite_height / 2) + (sprite_height / 2); //the distance of the two platforms is just made up of both their centers
		// just attach_dist itself doesn't work, it needs angle
		// image_angle - 90 because it makes sprite match the direction of game physics
		x = follow_target.x + lengthdir_x(attach_dist, image_angle - 90); // lengthdir helps find distance between two objects, with direction in mind
		y = follow_target.y + lengthdir_y(attach_dist, image_angle - 90);
		image_angle = follow_target.image_angle;
	}
	else if follow_target == noone || !instance_exists(follow_target)
	{
		is_following = false;
	}
	
	//////// Falling ////////
	if (is_following == false)
    {
        //vertical_speed += grav;
		y_length = lengthdir_y(vertical_speed, image_angle - 90);

        if (!place_meeting(x, y + y_length, oWall))
        {
            y += y_length;
            y = round(y);
        }
        else
        {
            // Snap to the ground
            while (!place_meeting(x, y + sign(vertical_speed), oWall)) //while we're still not touching exactly, get to a point where we are
            {
                y += sign(vertical_speed);
            }
			if place_meeting(x, y + sign(vertical_speed), oWall)
			{
				if first_time_grounded == true
				{
					print($"setting starting x to be: {x} \nsetting starting y to be {y} ");
					y_start = y;
					x_start = x;
					first_time_grounded = false;
				}
				
				resetObject();
			}

            vertical_speed = 0;
        }
    }
	
    x += horizontal_speed;
	x = round(x);
}

main();
