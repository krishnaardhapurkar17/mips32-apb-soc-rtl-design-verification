# Integrated CPU and APB SoC Demonstration

This small SoC connects the five-stage CPU to a combinational instruction ROM,
a 4 KiB word-addressed data RAM, a request/ready-to-APB bridge, and the GPIO,
UART TX, and timer peripherals.

## Address map

| Address range | Target |
|---|---|
| `0x0000_0000–0x0000_02FF` | APB peripheral subsystem |
| `0x0000_1000–0x0000_1FFF` | 4 KiB data RAM |
| Other | Data-interface error response |

The bridge holds the APB address/control/data through setup and access wait
states. The demo configures GPIO direction and output, programs the timer,
configures a four-clock UART bit period, transmits `0xA6`, and loops at a known
completion instruction. CPU interrupt handling is not implemented.

## Run

From Ubuntu/WSL in this directory:

```bash
make test
make lint
```

The Icarus test checks the RAM round-trip, eight completed stores, GPIO output
`42` and CPU readback, GPIO direction, timer status readback/IRQ, UART framing,
and absence of CPU exceptions. It writes `build/integrated_soc.log` and
`build/integrated_soc.vcd`.
`make lint` checks the integrated RTL with Verilator `--Wall` and saves
`build/verilator_lint.log`.

The instruction image is `program.hex`. The test uses two APB interconnect wait
cycles and a short UART divisor for simulation; these are demo settings, not
board-level clock or baud-rate claims.
