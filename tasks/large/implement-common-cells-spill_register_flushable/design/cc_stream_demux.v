module cc_stream_demux (
	inp_valid_i,
	inp_ready_o,
	oup_sel_i,
	oup_valid_o,
	oup_ready_i
);
	reg _sv2v_0;
	parameter [31:0] NumOup = 32'd1;
	localparam [31:0] LogNumOup = (NumOup > 32'd1 ? $unsigned($clog2(NumOup)) : 1'b1);
	input wire inp_valid_i;
	output wire inp_ready_o;
	input wire [LogNumOup - 1:0] oup_sel_i;
	output reg [NumOup - 1:0] oup_valid_o;
	input wire [NumOup - 1:0] oup_ready_i;
	always @(*) begin
		if (_sv2v_0)
			;
		oup_valid_o = 1'sb0;
		oup_valid_o[oup_sel_i] = inp_valid_i;
	end
	assign inp_ready_o = oup_ready_i[oup_sel_i];
	initial _sv2v_0 = 0;
endmodule
