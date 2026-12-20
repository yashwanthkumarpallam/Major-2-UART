 module uart_tx #(
    parameter CLKS_PER_BIT = 868
)(
    input wire clk,
    input wire rst,
    input wire tx_start,
    input wire [7:0] tx_data,
    output reg tx,
    output reg tx_busy
);

integer clk_count;
reg [3:0] bit_index;
reg [9:0] tx_frame;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        tx <= 1'b1;
        tx_busy <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
        tx_frame <= 10'h3FF;
    end else if (!tx_busy) begin
        tx <= 1'b1;
        if (tx_start) begin
            tx_frame <= {1'b1, tx_data, 1'b0};
            tx <= 1'b0;
            tx_busy <= 1'b1;
            clk_count <= 0;
            bit_index <= 0;
        end
    end else begin
        if (clk_count == CLKS_PER_BIT - 1) begin
            clk_count <= 0;
            if (bit_index == 9) begin
                tx <= 1'b1;
                tx_busy <= 1'b0;
            end else begin
                bit_index <= bit_index + 1'b1;
                tx <= tx_frame[bit_index + 1'b1];
            end
        end else begin
            clk_count <= clk_count + 1;
        end
    end
end

endmodule