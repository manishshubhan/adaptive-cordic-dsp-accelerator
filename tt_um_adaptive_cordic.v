/* SPDX-License-Identifier: Apache-2.0 */
// Tiny Tapeout serial wrapper for the adaptive CORDIC core.
// ui_in[0] serial input bit; ui_in[1] shift input; ui_in[2] start;
// ui_in[3] mode (0=rotation,1=vectoring); ui_in[5:4] precision;
// ui_in[6] shift result; uo_out[0] serial result, [1] done, [2] busy.
module tt_um_adaptive_cordic (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    reg [31:0] input_shift;
    reg [31:0] output_shift;
    wire signed [15:0] core_x_out, core_y_out;
    wire core_busy, core_done;

    cordic_core core (
        .clk(clk), .rst_n(rst_n), .start(ena && ui_in[2]),
        .mode(ui_in[3]), .iter_sel(ui_in[5:4]),
        .x_in(input_shift[31:16]), .y_in(input_shift[15:0]),
        .x_out(core_x_out), .y_out(core_y_out),
        .busy(core_busy), .done(core_done)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            input_shift <= 0;
            output_shift <= 0;
        end else if (ena) begin
            if (ui_in[1])
                input_shift <= {input_shift[30:0], ui_in[0]};
            if (core_done)
                output_shift <= {core_x_out, core_y_out};
            else if (ui_in[6])
                output_shift <= {output_shift[30:0], 1'b0};
        end
    end

    assign uo_out = {5'b0, core_busy, core_done, output_shift[31]};
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;
endmodule
