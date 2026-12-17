// Parameterized mod-N counter: counts 0..N-1, wraps to 0.
// tc (terminal count) is high while count == N-1.
module modn_counter #(
    parameter N = 10,
    parameter W = (N > 1) ? $clog2(N) : 1
)(
    input  wire         clk,
    input  wire         rst_n,   // async active-low reset
    input  wire         en,      // count enable
    input  wire         clr,     // sync clear (priority over en)
    output reg  [W-1:0] count,
    output wire         tc
);
    assign tc = (count == N-1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)       count <= {W{1'b0}};
        else if (clr)     count <= {W{1'b0}};
        else if (en)      count <= tc ? {W{1'b0}} : count + 1'b1;
    end
endmodule
