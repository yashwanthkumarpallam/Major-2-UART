 `timescale 1ns/1ps

module uart_tb;

reg clk = 0;
reg rst = 1;
reg tx_start = 0;
reg [7:0] tx_data = 0;

wire tx, tx_busy, rx_done;
wire [7:0] rx_data;

always #5 clk = ~clk;

uart_tx #(.CLKS_PER_BIT(16)) transmitter (
    .clk(clk),
    .rst(rst),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(tx),
    .tx_busy(tx_busy)
);

uart_rx #(.CLKS_PER_BIT(16)) receiver (
    .clk(clk),
    .rst(rst),
    .rx(tx),
    .rx_data(rx_data),
    .rx_done(rx_done)
);

task send_byte;
    input [7:0] data;
    begin
        @(negedge clk);
        tx_data = data;
        tx_start = 1;
        @(negedge clk);
        tx_start = 0;

        wait (rx_done == 1);
        if (rx_data !== data)
            $fatal(1, "FAIL: expected %h got %h", data, rx_data);

        $display("PASS: %h received", rx_data);
        wait (tx_busy == 0);
    end
endtask

initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, uart_tb);

    #30;
    rst = 0;

    send_byte(8'hA5);
    send_byte(8'h00);
    send_byte(8'hFF);
    send_byte(8'h55);

    $display("All UART tests passed");
    $finish;
end

initial begin
    #100000;
    $fatal(1, "FAIL: simulation timeout");
end

endmodule