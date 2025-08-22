module clk_divider (
    input  wire clk_in,     // 100 MHz input clock
    input  wire rst,        // active high reset
    output reg clk_025s,    // 0.25 s period clock
    output reg clk_05s,     // 0.5 s period clock
    output reg clk_1s       // 1.0 s period clock
);

    // Counter registers
    reg [24:0] cnt_025s = 0;  // need 25-bit counter
    reg [25:0] cnt_05s  = 0;  // need 26-bit counter
    reg [26:0] cnt_1s   = 0;  // need 27-bit counter

    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            cnt_025s <= 0;
            cnt_05s  <= 0;
            cnt_1s   <= 0;
            clk_025s <= 0;
            clk_05s  <= 0;
            clk_1s   <= 0;
        end else begin
            // 0.25s clock
            if (cnt_025s == 12_499_999) begin
                cnt_025s <= 0;
                clk_025s <= ~clk_025s;
            end else
                cnt_025s <= cnt_025s + 1;

            // 0.5s clock
            if (cnt_05s == 24_999_999) begin
                cnt_05s <= 0;
                clk_05s <= ~clk_05s;
            end else
                cnt_05s <= cnt_05s + 1;

            // 1s clock
            if (cnt_1s == 49_999_999) begin
                cnt_1s <= 0;
                clk_1s <= ~clk_1s;
            end else
                cnt_1s <= cnt_1s + 1;
        end
    end
endmodule
