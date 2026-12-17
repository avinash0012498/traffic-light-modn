`timescale 1ns/1ps
module tb_top;
    localparam DIV=4, TG=5, TY=2, TR=1;
    reg clk=0, rst_n=0; wire [2:0] ns, ew;
    integer errors=0, last=0, cyc=0, exp_ticks, k=0;
    reg [2:0] prev;
    top #(.CLK_HZ(DIV),.T_GREEN(TG),.T_YELLOW(TY),.T_ALLRED(TR)) dut(.clk(clk),.rst_n(rst_n),.ns(ns),.ew(ew));
    always #5 clk=~clk;
    always @(posedge clk) cyc<=cyc+1;
    // safety: never both green / green+yellow conflict
    always @(posedge clk) if (rst_n && ((ns[0]|ns[1]) && (ew[0]|ew[1]))) begin
        errors=errors+1; $display("FAIL conflict at %0t",$time); end
    // duration check on each state change (after first)
    always @(posedge clk) if (rst_n) begin
        if (dut.u_tl.state !== prev) begin
            if (k>0) begin
                case (prev) 3'd0,3'd3: exp_ticks=TG; 3'd1,3'd4: exp_ticks=TY; default: exp_ticks=TR; endcase
                if (cyc-last !== exp_ticks*DIV && k>1) begin errors=errors+1;
                    $display("FAIL state %0d lasted %0d clks, expected %0d",prev,cyc-last,exp_ticks*DIV); end
            end
            $display("t=%0t state %0d -> %0d  ns=%b ew=%b",$time,prev,dut.u_tl.state,ns,ew);
            last=cyc; prev=dut.u_tl.state; k=k+1;
        end
    end
    initial begin
        prev=3'd5; #22 rst_n=1;
        #(10*DIV*(2*(TG+TY+TR))*3);
        if (k<12) begin errors=errors+1; $display("FAIL too few transitions: %0d",k); end
        if (errors==0) $display("PASS tb_top"); else $display("FAILED: %0d errors",errors);
        $finish;
    end
endmodule
