`timescale 1ns/1ps
module tb_modn_counter;
    reg clk=0, rst_n=0, en=0, clr=0; wire [3:0] count; wire tc;
    integer errors=0, i;
    modn_counter #(.N(10)) dut(.clk(clk),.rst_n(rst_n),.en(en),.clr(clr),.count(count),.tc(tc));
    always #5 clk=~clk;
    initial begin
        #12 rst_n=1; en=1;
        for (i=0;i<25;i=i+1) begin
            @(negedge clk);
            if (count !== (i+1)%10) begin errors=errors+1; $display("FAIL i=%0d count=%0d",i,count); end
            if (tc !== (count==9)) begin errors=errors+1; $display("FAIL tc"); end
        end
        en=0; @(negedge clk); i=count; repeat(3) @(negedge clk);
        if (count !== i) begin errors=errors+1; $display("FAIL hold"); end
        clr=1; @(negedge clk); @(negedge clk);
        if (count !== 0) begin errors=errors+1; $display("FAIL clr"); end
        if (errors==0) $display("PASS tb_modn_counter"); else $display("FAILED: %0d errors",errors);
        $finish;
    end
endmodule
