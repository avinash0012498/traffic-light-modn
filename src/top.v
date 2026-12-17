// Top level: clock divider (mod-N counter -> 1 Hz tick) + traffic-light FSM.
module top #(
    parameter CLK_HZ = 50_000_000,
    parameter T_GREEN = 30, T_YELLOW = 4, T_ALLRED = 2
)(
    input  wire       clk,
    input  wire       rst_n,
    output wire [2:0] ns,
    output wire [2:0] ew
);
    wire tick;
    modn_counter #(.N(CLK_HZ)) u_div (
        .clk(clk), .rst_n(rst_n), .en(1'b1), .clr(1'b0), .count(), .tc(tick)
    );
    traffic_light #(.T_GREEN(T_GREEN), .T_YELLOW(T_YELLOW), .T_ALLRED(T_ALLRED))
        u_tl (.clk(clk), .rst_n(rst_n), .tick(tick), .ns(ns), .ew(ew));
endmodule
