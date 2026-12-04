`timescale 1ns/1ps

module apb_assertions (
    input logic        PCLK,
    input logic        PRESETn,
    input logic        PSEL,
    input logic        PENABLE,
    input logic        PWRITE,
    input logic [31:0] PADDR,
    input logic [31:0] PWDATA,
    input logic        PREADY,
    input logic        PSLVERR
);
    logic transfer_active;
    logic prior_psel;
    logic prior_penable;
    logic [31:0] held_address;
    logic held_pwrite;
    logic [31:0] held_pwdata;

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            transfer_active <= 1'b0;
            prior_psel <= 1'b0;
            prior_penable <= 1'b0;
        end else begin
            if (PSEL && PENABLE)
                if (!prior_psel)
                    $error("APB ACCESS occurred without SETUP");

            if (PSEL && PENABLE && prior_psel && prior_penable &&
                !PREADY) begin
                if (PADDR != held_address)
                    $error("APB address changed during wait");
                if (PWRITE != held_pwrite)
                    $error("APB write control changed during wait");
                if (PWRITE)
                    if (PWDATA != held_pwdata)
                        $error("APB write data changed during wait");
            end

            if (PSEL && !PENABLE) begin
                held_address <= PADDR;
                held_pwrite <= PWRITE;
                held_pwdata <= PWDATA;
            end

            transfer_active <= PSEL && PENABLE;
            prior_psel <= PSEL;
            prior_penable <= PENABLE;

            if (PSEL && PENABLE && !PREADY) begin
                assert (PADDR !== 32'hxxxx_xxxx);
                assert (PWRITE === PWRITE);
                if (PWRITE)
                    assert (PWDATA !== 32'hxxxx_xxxx);
            end

            if (transfer_active && PREADY)
                if (PSLVERR === 1'bx)
                    $error("APB error response unknown on completion");
        end
    end
endmodule
