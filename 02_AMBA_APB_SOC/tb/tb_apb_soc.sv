`timescale 1ns/1ps

module tb_apb_soc #(
    parameter integer WAIT_CYCLES = 2
);
    localparam logic [31:0] GPIO_DATA_ADDR = 32'h00000000;
    localparam logic [31:0] GPIO_DIR_ADDR = 32'h00000004;
    localparam logic [31:0] GPIO_INPUT_ADDR = 32'h00000008;
    localparam logic [31:0] UART_TXDATA_ADDR = 32'h00000100;
    localparam logic [31:0] UART_STATUS_ADDR = 32'h00000104;
    localparam logic [31:0] UART_CTRL_ADDR = 32'h00000108;
    localparam logic [31:0] UART_BAUDDIV_ADDR = 32'h0000010C;
    localparam logic [31:0] TIMER_COUNT_ADDR = 32'h00000200;
    localparam logic [31:0] TIMER_COMPARE_ADDR = 32'h00000204;
    localparam logic [31:0] TIMER_CTRL_ADDR = 32'h00000208;
    localparam logic [31:0] TIMER_STATUS_ADDR = 32'h0000020C;

    logic PCLK = 1'b0;
    logic PRESETn = 1'b0;
    logic PSEL = 1'b0;
    logic PENABLE = 1'b0;
    logic PWRITE = 1'b0;
    logic [31:0] PADDR = 32'b0;
    logic [31:0] PWDATA = 32'b0;
    logic [31:0] PRDATA;
    logic PREADY;
    logic PSLVERR;
    logic [31:0] gpio_input_i = 32'b0;
    logic [31:0] gpio_output_o;
    logic [31:0] gpio_direction_o;
    logic uart_tx_o;
    logic uart_busy_o;
    logic irq_o;
    integer completed_transactions = 0;
    integer checked_waits = 0;

    always #5 PCLK = !PCLK;

    apb_soc #(
        .APB_WAIT_CYCLES(WAIT_CYCLES),
        .UART_DEFAULT_BAUD_DIVISOR(32'd434)
    ) dut (.*);

    apb_assertions apb_assert_bind (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    task automatic apb_transfer(
        input logic        write_transfer,
        input logic [31:0] address,
        input logic [31:0] write_data,
        input logic        expected_error,
        output logic [31:0] read_data
    );
        integer waits;
        logic [31:0] held_address;
        logic [31:0] held_data;
        logic held_write;
        begin
            read_data = 32'b0;
            @(negedge PCLK);
            PADDR = address;
            PWDATA = write_data;
            PWRITE = write_transfer;
            PSEL = 1'b1;
            PENABLE = 1'b0;
            @(negedge PCLK);
            if (PREADY !== 1'b0)
                $fatal(1, "PREADY must be low during setup");
            PENABLE = 1'b1;
            #1;
            held_address = PADDR;
            held_data = PWDATA;
            held_write = PWRITE;
            waits = 0;
            while (!PREADY) begin
                if (PADDR !== held_address || PWDATA !== held_data ||
                    PWRITE !== held_write || !PSEL || !PENABLE)
                    $fatal(1, "APB control changed during wait state");
                @(negedge PCLK);
                waits = waits + 1;
                if (waits > WAIT_CYCLES + 2)
                    $fatal(1, "APB transfer timed out");
            end
            if (waits != WAIT_CYCLES)
                $fatal(1, "Expected %0d wait cycles, observed %0d",
                    WAIT_CYCLES, waits);
            if (PSLVERR !== expected_error)
                $fatal(1, "PSLVERR mismatch at address %08x", address);
            read_data = PRDATA;
            @(posedge PCLK);
            @(negedge PCLK);
            PSEL = 1'b0;
            PENABLE = 1'b0;
            PWRITE = 1'b0;
            completed_transactions = completed_transactions + 1;
            checked_waits = checked_waits + waits;
        end
    endtask

    task automatic apb_write(
        input logic [31:0] address,
        input logic [31:0] write_data,
        input logic expected_error
    );
        logic [31:0] ignored;
        begin
            apb_transfer(1'b1, address, write_data, expected_error, ignored);
        end
    endtask

    task automatic apb_read(
        input logic [31:0] address,
        input logic expected_error,
        output logic [31:0] read_data
    );
        apb_transfer(1'b0, address, 32'b0, expected_error, read_data);
    endtask

    task automatic apb_back_to_back_gpio;
        integer waits;
        logic [31:0] held_address;
        begin
            @(negedge PCLK);
            PADDR = GPIO_DIR_ADDR;
            PWDATA = 32'h0000_F0F0;
            PWRITE = 1'b1;
            PSEL = 1'b1;
            PENABLE = 1'b0;
            @(negedge PCLK);
            PENABLE = 1'b1;
            #1;
            waits = 0;
            while (!PREADY) begin
                @(negedge PCLK);
                waits = waits + 1;
            end
            if (waits != WAIT_CYCLES || PSLVERR)
                $fatal(1, "Back-to-back write did not complete as expected");
            @(posedge PCLK);
            @(negedge PCLK);
            PADDR = GPIO_DATA_ADDR;
            PWRITE = 1'b0;
            PENABLE = 1'b0;
            @(negedge PCLK);
            if (PREADY !== 1'b0)
                $fatal(1, "PREADY must be low in the second setup phase");
            PENABLE = 1'b1;
            #1;
            held_address = PADDR;
            waits = 0;
            while (!PREADY) begin
                if (PADDR !== held_address || PWRITE !== 1'b0 ||
                    !PSEL || !PENABLE)
                    $fatal(1, "APB controls changed during second wait state");
                @(negedge PCLK);
                waits = waits + 1;
            end
            if (waits != WAIT_CYCLES || PSLVERR ||
                PRDATA !== 32'hA5C3_7E19)
                $fatal(1, "Back-to-back read returned an incorrect result");
            @(posedge PCLK);
            @(negedge PCLK);
            PSEL = 1'b0;
            PENABLE = 1'b0;
            PWRITE = 1'b0;
            completed_transactions = completed_transactions + 2;
            checked_waits = checked_waits + (waits * 2);
        end
    endtask

    task automatic check_read(
        input logic [31:0] address,
        input logic [31:0] expected,
        input logic expected_error
    );
        logic [31:0] actual;
        begin
            apb_read(address, expected_error, actual);
            if (actual !== expected)
                $fatal(1, "Read %08x: expected %08x, got %08x",
                    address, expected, actual);
        end
    endtask

    integer bit_number;
    logic [7:0] uart_byte;
    logic [31:0] value;

    initial begin
        if (WAIT_CYCLES == 0)
            $dumpfile("build/apb_soc_zero_wait.vcd");
        else
            $dumpfile("build/apb_soc_wait2.vcd");
        $dumpvars(0, tb_apb_soc);
    end

    initial begin
        repeat (3) @(negedge PCLK);
        PRESETn = 1'b1;
        repeat (3) @(negedge PCLK);

        if (uart_tx_o !== 1'b1 || uart_busy_o !== 1'b0 || irq_o !== 1'b0)
            $fatal(1, "Reset outputs are incorrect");
        check_read(GPIO_DATA_ADDR, 32'b0, 1'b0);
        check_read(GPIO_DIR_ADDR, 32'b0, 1'b0);

        apb_write(GPIO_DATA_ADDR, 32'hA5C3_7E19, 1'b0);
        apb_write(GPIO_DIR_ADDR, 32'hFFFF_00FF, 1'b0);
        if (gpio_output_o !== 32'hA5C3_7E19 ||
            gpio_direction_o !== 32'hFFFF_00FF)
            $fatal(1, "GPIO output or direction register did not update");
        check_read(GPIO_DATA_ADDR, 32'hA5C3_7E19, 1'b0);
        check_read(GPIO_DIR_ADDR, 32'hFFFF_00FF, 1'b0);
        apb_back_to_back_gpio();
        check_read(GPIO_DIR_ADDR, 32'h0000_F0F0, 1'b0);

        gpio_input_i = 32'h1234_ABCD;
        repeat (3) @(negedge PCLK);
        check_read(GPIO_INPUT_ADDR, 32'h1234_ABCD, 1'b0);
        apb_write(GPIO_INPUT_ADDR, 32'h0, 1'b1);
        apb_write(GPIO_DATA_ADDR + 32'd1, 32'hFFFF_FFFF, 1'b1);

        apb_read(32'h0000_0300, 1'b1, value);
        if (value !== 32'b0)
            $fatal(1, "Unmapped read must return zero");

        apb_write(UART_BAUDDIV_ADDR, 32'd4, 1'b0);
        apb_write(UART_CTRL_ADDR, 32'd1, 1'b0);
        apb_write(UART_TXDATA_ADDR, 32'h0000_00A6, 1'b0);
        if (uart_tx_o !== 1'b0 || !uart_busy_o)
            $fatal(1, "UART did not enter the start bit");
        uart_byte = 8'hA6;
        for (bit_number = 0; bit_number < 8; bit_number = bit_number + 1) begin
            repeat (4) @(posedge PCLK);
            #1;
            if (uart_tx_o !== uart_byte[bit_number])
                $fatal(1, "UART bit %0d mismatch", bit_number);
        end
        repeat (4) @(posedge PCLK);
        #1;
        if (uart_tx_o !== 1'b1)
            $fatal(1, "UART stop bit must be high");
        while (uart_busy_o)
            @(negedge PCLK);
        check_read(UART_STATUS_ADDR, 32'h0000_0002, 1'b0);

        apb_write(UART_TXDATA_ADDR, 32'h0000_0055, 1'b0);
        apb_write(UART_TXDATA_ADDR, 32'h0000_00FF, 1'b1);
        while (uart_busy_o)
            @(negedge PCLK);
        check_read(UART_STATUS_ADDR, 32'h0000_0002, 1'b0);

        apb_write(TIMER_COMPARE_ADDR, 32'd3, 1'b0);
        apb_write(TIMER_CTRL_ADDR, 32'd5, 1'b0);
        repeat (8) @(negedge PCLK);
        check_read(TIMER_STATUS_ADDR, 32'd1, 1'b0);
        if (irq_o !== 1'b1)
            $fatal(1, "Timer interrupt did not assert on expiry");
        apb_write(TIMER_STATUS_ADDR, 32'd1, 1'b0);
        if (irq_o !== 1'b0)
            $fatal(1, "Timer interrupt did not clear");
        check_read(TIMER_CTRL_ADDR, 32'd0, 1'b0);

        apb_write(TIMER_CTRL_ADDR, 32'd7, 1'b0);
        repeat (8) @(negedge PCLK);
        check_read(TIMER_STATUS_ADDR, 32'd1, 1'b0);
        check_read(TIMER_CTRL_ADDR, 32'd3, 1'b0);
        apb_write(TIMER_CTRL_ADDR, 32'd2, 1'b0);
        apb_write(TIMER_STATUS_ADDR, 32'd1, 1'b0);
        if (irq_o !== 1'b0)
            $fatal(1, "Periodic timer interrupt did not clear when disabled");
        check_read(TIMER_STATUS_ADDR, 32'd0, 1'b0);

        if (completed_transactions < 15)
            $fatal(1, "Too few APB transactions were exercised");
        $display("PASS: %0d APB transactions; %0d wait cycles; GPIO, UART, one-shot/periodic timer, error, reset",
            completed_transactions, checked_waits);
        $finish;
    end

    initial begin
        #200000;
        $fatal(1, "Testbench watchdog expired");
    end
endmodule
