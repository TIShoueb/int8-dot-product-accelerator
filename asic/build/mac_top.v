module mac_datapath (
	clk,
	acc_clr,
	acc_en,
	in_a,
	in_b,
	out_data
);
	input wire clk;
	input wire acc_clr;
	input wire acc_en;
	localparam signed [31:0] mac_pkg_OP_WIDTH = 8;
	input wire signed [7:0] in_a;
	input wire signed [7:0] in_b;
	localparam signed [31:0] mac_pkg_OUT_WIDTH = 20;
	output wire signed [19:0] out_data;
	localparam signed [31:0] mac_pkg_ACC_WIDTH = 18;
	(* use_dsp = "yes" *) reg signed [17:0] acc;
	assign out_data = {{mac_pkg_OUT_WIDTH - mac_pkg_ACC_WIDTH {acc[17]}}, acc};
	always @(posedge clk)
		if (acc_clr)
			acc <= 1'sb0;
		else if (acc_en)
			acc <= acc + (in_a * in_b);
		else
			acc <= acc;
endmodule
`default_nettype wire
module mac_controlpath (
	clk,
	rst,
	in_valid,
	in_ready,
	out_ready,
	out_valid,
	acc_en,
	acc_clr
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire in_valid;
	output reg in_ready;
	input wire out_ready;
	output reg out_valid;
	output wire acc_en;
	output wire acc_clr;
	reg next_state;
	reg state;
	reg [2:0] cnt;
	reg [2:0] cnt_next;
	assign acc_en = in_ready && in_valid;
	assign acc_clr = rst || (out_ready && out_valid);
	always @(*) begin
		if (_sv2v_0)
			;
		out_valid = 1'b0;
		in_ready = 1'b0;
		cnt_next = cnt;
		next_state = state;
		case (state)
			1'd0:
				if (cnt <= 3) begin
					in_ready = !rst;
					if (in_valid)
						cnt_next = cnt + 1;
				end
				else if (cnt == 4) begin
					out_valid = !rst;
					if (out_ready) begin
						cnt_next = 0;
						next_state = 1'd0;
					end
					else
						next_state = 1'd1;
				end
			1'd1: begin
				out_valid = !rst;
				if (out_ready) begin
					cnt_next = 0;
					next_state = 1'd0;
				end
			end
		endcase
	end
	always @(posedge clk)
		if (rst) begin
			state <= 1'd0;
			cnt <= 1'sb0;
		end
		else begin
			state <= next_state;
			cnt <= cnt_next;
		end
	initial _sv2v_0 = 0;
endmodule
module mac_top (
	clk,
	rst,
	in_valid,
	in_ready,
	out_ready,
	out_valid,
	in_a,
	in_b,
	out_data
);
	input wire clk;
	input wire rst;
	input wire in_valid;
	output wire in_ready;
	input wire out_ready;
	output wire out_valid;
	localparam signed [31:0] mac_pkg_OP_WIDTH = 8;
	input wire signed [7:0] in_a;
	input wire signed [7:0] in_b;
	localparam signed [31:0] mac_pkg_OUT_WIDTH = 20;
	output wire signed [19:0] out_data;
	wire acc_en;
	wire acc_clr;
	mac_controlpath u_mac_controlpath(
		.clk(clk),
		.rst(rst),
		.in_valid(in_valid),
		.in_ready(in_ready),
		.out_ready(out_ready),
		.out_valid(out_valid),
		.acc_en(acc_en),
		.acc_clr(acc_clr)
	);
	mac_datapath u_mac_datapath(
		.clk(clk),
		.acc_clr(acc_clr),
		.acc_en(acc_en),
		.in_a(in_a),
		.in_b(in_b),
		.out_data(out_data)
	);
endmodule