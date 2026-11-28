/*
 * Copyright (c) 2026 Artemis Gouvi
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_artemisgouvi_stopwatch (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock (10 MHz)
    input  wire       rst_n     // reset_n - low to reset
);

  // Input control mapping
  wire start_en  = |(ui_in & 8'b00000001); // 1: count, 0: pause
  wire clear_cnt = |(ui_in & 8'b00000010); // synchronous clear
  wire fast_10x  = |(ui_in & 8'b00000100); // 10x speed for board demo
  wire hold_mins = |(ui_in & 8'b00001000); // lock display on minutes
  wire sim_mode  = |(ui_in & 8'b00010000); // fast clock division for testbench

  // 10 MHz clock divider threshold (1 sec = 10,000,000 cycles)
  wire [23:0] div_limit = sim_mode ? 24'd15 :
                          fast_10x ? 24'd999_999 :
                                     24'd9_999_999;

  reg [23:0] clk_div;
  reg [3:0]  sec_ones; // 0-9
  reg [3:0]  sec_tens; // 0-5
  reg [3:0]  min_ones; // 0-9
  reg [3:0]  min_tens; // 0-5
  reg [6:0]  seg_out;

  // Synchronous BCD stopwatch counter (00:00 to 59:59)
  always @(posedge clk) begin
    if (!rst_n || clear_cnt) begin
      clk_div  <= 24'd0;
      sec_ones <= 4'd0;
      sec_tens <= 4'd0;
      min_ones <= 4'd0;
      min_tens <= 4'd0;
    end else if (start_en) begin
      if (clk_div >= div_limit) begin
        clk_div <= 24'd0;
        if (sec_ones == 4'd9) begin
          sec_ones <= 4'd0;
          if (sec_tens == 4'd5) begin
            sec_tens <= 4'd0;
            if (min_ones == 4'd9) begin
              min_ones <= 4'd0;
              if (min_tens == 4'd5)
                min_tens <= 4'd0;
              else
                min_tens <= min_tens + 4'd1;
            end else begin
              min_ones <= min_ones + 4'd1;
            end
          end else begin
            sec_tens <= sec_tens + 4'd1;
          end
        end else begin
          sec_ones <= sec_ones + 4'd1;
        end
      end else begin
        clk_div <= clk_div + 24'd1;
      end
    end
  end

  // Time-division multiplexing across 4 quarters of each second (MM:SS)
  wire [23:0] t_q1 = sim_mode ? 24'd4  : (fast_10x ? 24'd250_000 : 24'd2_500_000);
  wire [23:0] t_q2 = sim_mode ? 24'd8  : (fast_10x ? 24'd500_000 : 24'd5_000_000);
  wire [23:0] t_q3 = sim_mode ? 24'd12 : (fast_10x ? 24'd750_000 : 24'd7_500_000);

  reg [3:0] active_bcd;
  reg       dp_en;

  always @(*) begin
    if (hold_mins) begin
      if (clk_div < t_q2) begin
        active_bcd = min_tens;
        dp_en      = 1'b1;
      end else begin
        active_bcd = min_ones;
        dp_en      = 1'b1;
      end
    end else if (clk_div < t_q1) begin
      active_bcd = min_tens;
      dp_en      = 1'b1; // DP active during minutes
    end else if (clk_div < t_q2) begin
      active_bcd = min_ones;
      dp_en      = 1'b1; // DP active during minutes
    end else if (clk_div < t_q3) begin
      active_bcd = sec_tens;
      dp_en      = 1'b0; // DP off during seconds
    end else begin
      active_bcd = sec_ones;
      dp_en      = 1'b0; // DP off during seconds
    end
  end

  // BCD to 7-segment decoder (common cathode)
  always @(*) begin
    case (active_bcd)
      4'd0: seg_out = 7'b0111111;
      4'd1: seg_out = 7'b0000110;
      4'd2: seg_out = 7'b1011011;
      4'd3: seg_out = 7'b1001111;
      4'd4: seg_out = 7'b1100110;
      4'd5: seg_out = 7'b1101101;
      4'd6: seg_out = 7'b1111101;
      4'd7: seg_out = 7'b0000111;
      4'd8: seg_out = 7'b1111111;
      4'd9: seg_out = 7'b1101111;
      default: seg_out = 7'b0000000;
    endcase
  end

  assign uo_out  = {dp_en, seg_out};
  assign uio_out = 8'b00000000;
  assign uio_oe  = 8'b00000000;

  wire _unused = &{ena, uio_in, ui_in[7:5], 1'b0};

endmodule
