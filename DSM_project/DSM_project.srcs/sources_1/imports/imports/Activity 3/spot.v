module spot (
input wire clk,
input wire spot_in,
output wire spot_out);

reg b;

always @(posedge clk) begin
     b <= spot_in;
end
     
assign spot_out = ~b & spot_in;

endmodule