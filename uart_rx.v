 module uart_rx #(
    parameter CLKS_PER_BIT = 868
)(
    input wire clk,
    input wire rst,
    input wire rx,
    output reg [7:0] rx_data,
    output reg rx_done
);

reg [1:0] state;
integer clk_count;
reg [2:0] bit_index;
reg [7:0] rx_shift;

localparam IDLE  = 2'd0,
           START = 2'd1,
           DATA  = 2'd2,
           STOP  = 2'd3;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        clk_count <= 0;
        bit_index <= 0;
        rx_shift <= 0;
        rx_data <= 0;
        rx_done <= 0;
    end else begin
        rx_done <= 0;

        case (state)
            IDLE: begin
                clk_count <= 0;
                bit_index <= 0;
                if (!rx)
                    state <= START;
            end

            START: begin
                if (clk_count == CLKS_PER_BIT / 2 - 1) begin
                    clk_count <= 0;
                    if (!rx)
                        state <= DATA;
                    else
                        state <= IDLE;
                end else
                    clk_count <= clk_count + 1;
            end

            DATA: begin
                if (clk_count == CLKS_PER_BIT - 1) begin
                    clk_count <= 0;
                    rx_shift[bit_index] <= rx;

                    if (bit_index == 7)
                        state <= STOP;
                    else
                        bit_index <= bit_index + 1'b1;
                end else
                    clk_count <= clk_count + 1;
            end

            STOP: begin
                if (clk_count == CLKS_PER_BIT - 1) begin
                    clk_count <= 0;
                    if (rx) begin
                        rx_data <= rx_shift;
                        rx_done <= 1;
                    end
                    state <= IDLE;
                end else
                    clk_count <= clk_count + 1;
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule