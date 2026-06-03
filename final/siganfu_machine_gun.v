`timescale 1ms / 100ns

module siganfu_machine_gun (
	input sysclk, 
	input reboot, // 1 -> reset
	input target_locked, // Locked ->  1  , Lost-> 0
	input is_enemy, // 
	input fire_command, // combatant wish to fire -> 1 / default -> (0)
	input firing_mode, // 0 single(default), 1 auto
	input overheat_sensor, 
	output reg[2:0] current_state, // 000->idle | 001 -> shoot_single |  010 -> shoot_auto | 011 ->reload | 100 -> overheat | 101->downfall
	output reg criticality_alert, // going HIGH when last magazine loads to the gun
	output reg fire_trigger // auto cyclic manner(high->low)
);
	reg[4:0] counter;
	reg[1:0] magazine;
	reg[1:0] reload;
	reg fired;
localparam IDLE = 3'b000, SINGLE = 3'b001, AUTO = 3'b010, RELOAD = 3'b011, OVERHEAT = 3'b100, DOWNFALL = 3'b101;


initial begin
    current_state = 3'b000;
    criticality_alert = 1'b0;
    counter = 5'b00000;
    fired = 0;
    magazine = 2'b11;
    reload = 2'b00;
end
always@(reboot)begin
    if(reboot == 1)begin
        current_state = 3'b000;
        criticality_alert = 1'b0;
        counter = 5'b00000;
        fired = 0;
        magazine = 2'b11;
        reload = 2'b00;
        current_state = IDLE;
        #3;
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 0)begin
            current_state = SINGLE;
            fire_trigger = 1;
            fired = 1;
        end
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 1)begin
            current_state = AUTO;
            fire_trigger = 1;
        end
        if(fire_command == 0 || is_enemy == 0 || target_locked == 0)begin
            current_state = IDLE;
        end
    end
end
always@(magazine)begin
    if(magazine == 2'b00)begin
        criticality_alert = 1'b1;
    end
    else
    criticality_alert=1'b0;
end

always @(fire_trigger)
begin
    if(fire_trigger == 1)
        counter <= counter + 5'b00001;
    if(counter == 5'b11001)begin
        if(magazine == 2'b00)begin
            current_state = DOWNFALL;
        end
        reload = 2'b01;
        counter = 5'b00000;
        if(overheat_sensor)begin       
            current_state = OVERHEAT;
            #100;
        end 
        if(current_state == AUTO) begin
            if(magazine != 2'b00)
                current_state = RELOAD;
                #50;
                if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 0)begin
                    current_state = SINGLE;
                    fire_trigger = 1;
                    fired = 1;
                end
                if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 1)begin
                    current_state = AUTO;
                    fire_trigger = 1;
                end
                if(fire_command == 0 || is_enemy == 0 || target_locked == 0)begin
                    current_state = IDLE;
                end
                magazine <= magazine - 2'b01;                
            end
    end
end


always @(posedge sysclk) begin
    if(overheat_sensor)begin
        current_state = OVERHEAT;
        #100;
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 0)begin
            current_state = SINGLE;
            fire_trigger = 1;
            fired = 1;
        end
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 1)begin
            current_state = AUTO;
            fire_trigger = 1;
        end 
        if(fire_command == 0 || is_enemy == 0 || target_locked == 0)begin
            current_state = IDLE;
        end
    end
    if(current_state == AUTO)begin
        fire_trigger=1;
    end
    if(current_state == SINGLE && fired == 0)begin
        fire_trigger = fire_command && is_enemy && target_locked;
        fired = 1;
    end
    if(reload == 2'b10 && current_state == SINGLE)begin
        current_state = RELOAD;
        #50;
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 0)begin
            current_state = SINGLE;
            fire_trigger = 1;
            fired = 1;
        end
        if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 1)begin
            current_state = AUTO;
            fire_trigger = 1;
        end
        reload = 2'b00;
    end
    if(reload == 2'b01 && current_state == SINGLE)
        reload = reload + 2'b01;
end

always@(negedge sysclk) begin
    fire_trigger=0;
end
    
    
always @(overheat_sensor or fire_command or is_enemy or target_locked)
begin
    case(current_state)
        IDLE:begin
            if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 0)begin
                current_state = SINGLE;
                fire_trigger = 1;
                fired = 1;
            end
            if(fire_command == 1 && is_enemy == 1 && target_locked == 1 && firing_mode == 1)begin
                current_state = AUTO;
            end
        end
        SINGLE:begin
            if(fire_command == 0 || is_enemy == 0 || target_locked == 0)begin
                current_state = IDLE;
                fired = 0;
            end
        end
        AUTO:begin
            if(fire_command == 0 || is_enemy == 0 || target_locked == 0)begin
                current_state = IDLE;
                fired = 0;
            end
        end
    endcase           
end 


endmodule
