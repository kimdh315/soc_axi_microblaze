module GPIO_IP (
	input  [7:0] cr,
	output [7:0] idr,
	input  [7:0] odr,
	inout  [7:0] io_port
);

	genvar i;
	generate
		for (i = 0; i < 8; i = i + 1) begin
			assign io_port[i] = cr[i] ? odr[i] : 1'bz;
			assign idr[i] = cr[i] ? 1'bz : io_port[i];
		end
	endgenerate
endmodule