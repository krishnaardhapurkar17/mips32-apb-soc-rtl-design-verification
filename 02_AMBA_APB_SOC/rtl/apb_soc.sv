`timescale 1ns/1ps

module apb_soc #(
    parameter integer APB_WAIT_CYCLES = 0,
    parameter logic [31:0] UART_DEFAULT_BAUD_DIVISOR = 32'd434
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR,
    input  logic [31:0] gpio_input_i,
    output logic [31:0] gpio_output_o,
    output logic [31:0] gpio_direction_o,
    output logic        uart_tx_o,
    output logic        uart_busy_o,
    output logic        irq_o
);
    logic wait_complete;
    logic psel_gpio;
    logic psel_uart;
    logic psel_timer;
    logic mapped_address;
    logic [31:0] gpio_prdata;
    logic [31:0] uart_prdata;
    logic [31:0] timer_prdata;
    logic gpio_pready;
    logic uart_pready;
    logic timer_pready;
    logic gpio_pslverr;
    logic uart_pslverr;
    logic timer_pslverr;
    logic [31:0] selected_prdata;
    logic selected_pready;
    logic selected_pslverr;

    generate
        if (APB_WAIT_CYCLES == 0) begin : gen_zero_wait
            assign wait_complete = 1'b1;
        end else begin : gen_wait_states
            localparam integer WAIT_COUNT_WIDTH =
                (APB_WAIT_CYCLES < 1) ? 1 : $clog2(APB_WAIT_CYCLES + 1);
            localparam logic [WAIT_COUNT_WIDTH-1:0] WAIT_COUNT_LIMIT =
                WAIT_COUNT_WIDTH'(APB_WAIT_CYCLES);
            logic [WAIT_COUNT_WIDTH-1:0] wait_count;

            assign wait_complete = (wait_count >= WAIT_COUNT_LIMIT);

            always_ff @(posedge PCLK or negedge PRESETn) begin
                if (!PRESETn) begin
                    wait_count <= '0;
                end else if (!PSEL || !PENABLE || PREADY) begin
                    wait_count <= '0;
                end else if (wait_count < WAIT_COUNT_LIMIT) begin
                    wait_count <= wait_count + 1'b1;
                end
            end
        end
    endgenerate

    assign psel_gpio = PSEL && (PADDR[31:8] == 24'h000000) &&
                       (PADDR[1:0] == 2'b00);
    assign psel_uart = PSEL && (PADDR[31:8] == 24'h000001) &&
                       (PADDR[1:0] == 2'b00);
    assign psel_timer = PSEL && (PADDR[31:8] == 24'h000002) &&
                        (PADDR[1:0] == 2'b00);
    assign mapped_address = psel_gpio || psel_uart || psel_timer;

    apb_gpio gpio (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(psel_gpio),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PREADY_i(PREADY),
        .gpio_input_i(gpio_input_i),
        .PRDATA(gpio_prdata),
        .PREADY_o(gpio_pready),
        .PSLVERR(gpio_pslverr),
        .gpio_output_o(gpio_output_o),
        .gpio_direction_o(gpio_direction_o)
    );

    apb_uart_tx #(
        .DEFAULT_BAUD_DIVISOR(UART_DEFAULT_BAUD_DIVISOR)
    ) uart_tx (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(psel_uart),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PREADY_i(PREADY),
        .PRDATA(uart_prdata),
        .PREADY_o(uart_pready),
        .PSLVERR(uart_pslverr),
        .uart_tx_o(uart_tx_o),
        .uart_busy_o(uart_busy_o)
    );

    apb_timer timer (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(psel_timer),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR[7:0]),
        .PWDATA(PWDATA),
        .PREADY_i(PREADY),
        .PRDATA(timer_prdata),
        .PREADY_o(timer_pready),
        .PSLVERR(timer_pslverr),
        .irq_o(irq_o)
    );

    always_comb begin
        selected_prdata = 32'b0;
        selected_pready = 1'b1;
        selected_pslverr = 1'b0;
        if (psel_gpio) begin
            selected_prdata = gpio_prdata;
            selected_pready = gpio_pready;
            selected_pslverr = gpio_pslverr;
        end else if (psel_uart) begin
            selected_prdata = uart_prdata;
            selected_pready = uart_pready;
            selected_pslverr = uart_pslverr;
        end else if (psel_timer) begin
            selected_prdata = timer_prdata;
            selected_pready = timer_pready;
            selected_pslverr = timer_pslverr;
        end
    end

    always @* begin
        PREADY = 1'b0;
        PRDATA = 32'b0;
        PSLVERR = 1'b0;
        if (PSEL && PENABLE) begin
            PREADY = selected_pready && wait_complete;
            if (PREADY) begin
                PRDATA = selected_prdata;
                PSLVERR = !mapped_address || (PADDR[1:0] != 2'b00) ||
                          selected_pslverr;
            end
        end
    end
endmodule
