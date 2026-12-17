// Two-way intersection controller (Moore FSM). Time base = 'tick' (1 per second).
// A mod-N counter serves as the per-state timer.
// Light encoding: {R, Y, G}
module traffic_light #(
    parameter T_GREEN  = 5,
    parameter T_YELLOW = 2,
    parameter T_ALLRED = 1
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,
    output reg  [2:0] ns,
    output reg  [2:0] ew
);
    localparam [2:0] NS_G = 3'd0, NS_Y = 3'd1, RED1 = 3'd2,
                     EW_G = 3'd3, EW_Y = 3'd4, RED2 = 3'd5;
    localparam G_ON = 3'b001, Y_ON = 3'b010, R_ON = 3'b100;

    localparam M1  = (T_GREEN > T_YELLOW) ? T_GREEN : T_YELLOW;
    localparam MAXD = (M1 > T_ALLRED) ? M1 : T_ALLRED;

    reg  [2:0] state, next;
    reg  [7:0] dur;
    wire [$clog2(MAXD)-1:0] cnt;
    wire done;

    // Timer: mod-N counter, cleared on every state change
    modn_counter #(.N(MAXD)) u_timer (
        .clk(clk), .rst_n(rst_n), .en(tick), .clr(done), .count(cnt), .tc()
    );

    always @(*) begin
        case (state)
            NS_G, EW_G: dur = T_GREEN;
            NS_Y, EW_Y: dur = T_YELLOW;
            default:    dur = T_ALLRED;
        endcase
    end

    assign done = tick && (cnt == dur - 1);

    always @(*) begin
        next = state;
        if (done) case (state)
            NS_G: next = NS_Y;
            NS_Y: next = RED1;
            RED1: next = EW_G;
            EW_G: next = EW_Y;
            EW_Y: next = RED2;
            default: next = NS_G;
        endcase
    end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) state <= RED2;   // safe start: all red, then NS green
        else        state <= next;

    always @(*) begin
        ns = R_ON; ew = R_ON;
        case (state)
            NS_G: ns = G_ON;
            NS_Y: ns = Y_ON;
            EW_G: ew = G_ON;
            EW_Y: ew = Y_ON;
            default: ;
        endcase
    end
endmodule
