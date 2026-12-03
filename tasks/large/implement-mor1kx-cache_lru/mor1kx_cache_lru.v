module mor1kx_cache_lru(/*AUTOARG*/
   // Outputs
   update, lru_pre, lru_post,
   // Inputs
   current, access
   );

	parameter NUMWAYS = 2;
	localparam WIDTH = NUMWAYS*(NUMWAYS-1) >> 1;
	input [WIDTH-1:0]        current;
	output reg [WIDTH-1:0]   update;
	input [NUMWAYS-1:0]      access;
	output reg [NUMWAYS-1:0] lru_pre;
	output reg [NUMWAYS-1:0] lru_post;

	// TODO: implement the module body (see spec.md).

endmodule
