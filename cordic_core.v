/* SPDX-License-Identifier: Apache-2.0 */
// Adaptive-precision, iterative CORDIC core.
// Data format at the interface: signed Q3.12. Internal datapath: signed Q4.16.
// mode=0: rotation (x_in=amplitude, y_in=angle in radians); outputs amplitude*cos(angle), amplitude*sin(angle).
// mode=1: vectoring (x_in,y_in=vector); outputs magnitude, atan2(y,x).
// Supported angle convergence range without quadrant pre-rotation: approximately +/-1.743 radians.
module cordic_core (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              start,
    input  wire              mode,
    input  wire [1:0]        iter_sel, // 00=8, 01=12, 10/11=16 iterations
    input  wire signed [15:0] x_in,
    input  wire signed [15:0] y_in,
    output reg  signed [15:0] x_out,
    output reg  signed [15:0] y_out,
    output reg               busy,
    output reg               done
);
    reg signed [19:0] x, y, z;
    reg [4:0] iter;
    reg [4:0] iter_limit;
    reg mode_r;
    reg signed [19:0] x_shift, y_shift;
    reg signed [19:0] x_next, y_next, z_next;

    function signed [19:0] atan_lut;
        input [4:0] index;
        begin
            case (index)
                5'd0: atan_lut = 20'sd51472; // atan(1.0)
                5'd1: atan_lut = 20'sd30386;
                5'd2: atan_lut = 20'sd16055;
                5'd3: atan_lut = 20'sd8148;
                5'd4: atan_lut = 20'sd4090;
                5'd5: atan_lut = 20'sd2045;
                5'd6: atan_lut = 20'sd1024;
                5'd7: atan_lut = 20'sd512;
                5'd8: atan_lut = 20'sd256;
                5'd9: atan_lut = 20'sd128;
                5'd10: atan_lut = 20'sd64;
                5'd11: atan_lut = 20'sd32;
                5'd12: atan_lut = 20'sd16;
                5'd13: atan_lut = 20'sd8;
                5'd14: atan_lut = 20'sd4;
                default: atan_lut = 20'sd2;
            endcase
        end
    endfunction

    // Combinational micro-rotation for the current iteration.
    always @* begin
        x_shift = x >>> iter;
        y_shift = y >>> iter;
        if (!mode_r) begin // rotation
            if (z >= 0) begin
                x_next = x - y_shift;
                y_next = y + x_shift;
                z_next = z - atan_lut(iter);
            end else begin
                x_next = x + y_shift;
                y_next = y - x_shift;
                z_next = z + atan_lut(iter);
            end
        end else begin // vectoring
            if (y >= 0) begin
                x_next = x + y_shift;
                y_next = y - x_shift;
                z_next = z + atan_lut(iter);
            end else begin
                x_next = x - y_shift;
                y_next = y + x_shift;
                z_next = z - atan_lut(iter);
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x <= 0; y <= 0; z <= 0;
            x_out <= 0; y_out <= 0;
            iter <= 0; iter_limit <= 16;
            mode_r <= 0; busy <= 0; done <= 0;
        end else begin
            done <= 1'b0;
            if (start && !busy) begin
                mode_r <= mode;
                iter <= 0;
                case (iter_sel)
                    2'b00: iter_limit <= 8;
                    2'b01: iter_limit <= 12;
                    default: iter_limit <= 16;
                endcase
                if (!mode) begin
                    // Pre-scale amplitude by inverse CORDIC gain (0.6072529).
                    x <= ($signed(x_in) * 36'sd39797) >>> 12;
                    y <= 0;
                    z <= $signed(y_in) <<< 4;
                end else begin
                    x <= ($signed(x_in) * 36'sd39797) >>> 12;
                    y <= ($signed(y_in) * 36'sd39797) >>> 12;
                    z <= 0;
                end
                busy <= 1'b1;
            end else if (busy) begin
                x <= x_next;
                y <= y_next;
                z <= z_next;
                if (iter == iter_limit - 1'b1) begin
                    x_out <= x_next[19:4];
                    y_out <= z_next[19:4];
                    // In rotation mode y is the sine result; in vectoring mode y_out is angle.
                    if (!mode_r)
                        y_out <= y_next[19:4];
                    busy <= 1'b0;
                    done <= 1'b1;
                end else begin
                    iter <= iter + 1'b1;
                end
            end
        end
    end
endmodule
