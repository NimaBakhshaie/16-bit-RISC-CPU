module pc_vga(clk, reset, en, counter, vga_write, 
              vga_x, vga_y, color, done);

    input clk, reset, en;
    input [7:0] counter;

    output reg [9:0] vga_x;
    output reg [8:0] vga_y;
    output [2:0] color;
    output reg vga_write;
    output done;

    reg x;

    wire r, d;
    wire [4:0] current_x, current_y;
    wire [9:0] pixel_address;
    wire [3:0] a, b;

    reg [2:0] states, next_states;

    parameter [2:0] IDLE     = 3'b000,
                    DRAW_ONE = 3'b001,
                    PAUSE    = 3'b010,
                    DRAW_TWO = 3'b011,
                    DONE     = 3'b100;

    // FSM: Next-state logic
    always @(*) begin
        next_states = states;

        case (states)
            IDLE: begin
                if (en)
                    next_states = DRAW_ONE;
            end

            DRAW_ONE: begin
                if (d)
                    next_states = PAUSE;
            end

            PAUSE: begin
                next_states = DRAW_TWO;
            end

            DRAW_TWO: begin
                if (d)
                    next_states = DONE;
            end

            DONE: begin
                next_states = DONE;
            end

            default: next_states = IDLE;
        endcase
    end

    always @(posedge clk) begin
        if (!reset)
            states <= IDLE;
        else
            states <= next_states;
    end

    always @(posedge clk) begin
        if (!reset)
            x <= 0;
        else if (states == IDLE)
            x <= 0;
        else if (states == PAUSE)
            x <= 1;
    end

    assign a = counter[7:4];
    assign b = counter[3:0];

    hex_memory hex (clk,{x ? b : a, pixel_address},color);
    sprite_write sw (clk,r,d,pixel_address,current_x,current_y);
    assign r = !reset ||!(states == DRAW_ONE || states == DRAW_TWO);
    assign done = (states == DONE);

    //VGA Output
    always @(posedge clk) begin
        if (!reset) begin
            vga_x <= 0;
            vga_y <= 0;
            vga_write <= 0;
        end

        else begin
            vga_x <= 139 + 42*x + current_x;
            vga_y <= 377 + current_y;
            vga_write <= (states == DRAW_ONE || states == DRAW_TWO) && !d;
        end
    end
endmodule