# Verification Record

## Reproduction — 2026-12-13

Environment: Vivado/XSim/Vitis 2020.2, Windows, Basys 3 project. The following is a transcription of user-supplied console outputs and IDE screenshots from the actual rebuild. Absolute local paths, session details and unrelated log lines are omitted. No new execution is claimed by the documentation author.

### XSim: AXI SPI

```text
SCLK = 1MHz
PASS : TX = aa, RX = aa
PASS : TX = 55, RX = 55
SCLK = 10MHz
PASS : TX = 96, RX = 96
PASS : TX = 3d, RX = 3d
ALL TEST PASS
$finish called at time : 21680 ns
```

The original testbench also checks SR/BRR reset values, AXI responses, TDR readback, BRR change and RX_FLAG clearing after RDR read. All completed without reported error/fatal in the supplied log.

### XSim: Master–Slave

```text
PASS : MASTER RX = 55, SLAVE RX = aa
PASS : MASTER RX = 3d, SLAVE RX = 96
PASS : MASTER RX = 55, SLAVE RX = aa
PASS : MASTER RX = 3d, SLAVE RX = 96
$finish called at time : 19400 ns
```

First two cases: 1 MHz; next two: 10 MHz, according to the TB source.

### XSim: SPI–FND

```text
RX = aa, DEC = 170, COM = 1101, SEG = f8
RX = aa, DEC = 170, COM = 1011, SEG = f9
RX = aa, DEC = 170, COM = 0111, SEG = c0
RX = aa, DEC = 170, COM = 1110, SEG = c0
RX = 55, DEC = 85, COM = 1101, SEG = 80
RX = 55, DEC = 85, COM = 1011, SEG = c0
RX = 55, DEC = 85, COM = 0111, SEG = c0
RX = 55, DEC = 85, COM = 1110, SEG = 92
RX = ff, DEC = 255, COM = 1101, SEG = 92
RX = ff, DEC = 255, COM = 1011, SEG = a4
RX = ff, DEC = 255, COM = 0111, SEG = c0
RX = ff, DEC = 255, COM = 1110, SEG = 92
$finish called at time : 11500055 ns
```

| RX | Thousands (0111) | Hundreds (1011) | Tens (1101) | Ones (1110) | Display |
| --- | --- | --- | --- | --- | --- |
| AA | C0 | F9 | F8 | C0 | 0170 |
| 55 | C0 | C0 | 80 | 92 | 0085 |
| FF | C0 | A4 | 92 | 92 | 0255 |

3 RX comparisons succeeded. The 12 observed COM/SEG combinations match the expected active-low patterns; this was a manual log review, not 12 automatic assertions.

### XSim: Master standalone

```text
$finish called at time : 4425 ns
```

Compile, elaboration and completion confirmed. Automatic data checks are absent from the original TB.

### Vivado / Vitis

- `RESTORE_PROJECT_PASS` reported after BD validation, output products, wrapper and constraints setup.
- Synthesis, implementation and `write_bitstream Complete` confirmed in Vivado screenshots. XSA was exported and its MicroBlaze processor recognized in Vitis.
- Rebuilt timing: WNS +0.780 ns, TNS 0.000 ns, WHS +0.046 ns, THS 0.000 ns, WPWS +3.000 ns, TPWS 0.000 ns; 0 failing endpoints for setup, hold and pulse width. User specified timing constraints met. This is not external electrical timing validation.
- Restore log warnings: Windows path length, reset interface naming, clock interface association and generated UARTLite OOC XDC overwrite. Restoration completed despite warnings. New comprehensive DRC report was not collected.
- Vitis Debug: `main.c` compiled, `axi_spi_fnd.elf` linked; `Build Finished`. Size: text 5320, data 268, bss 3108, total 8696 bytes (section size sum, not file size).

Evidence: [timing screenshot crop](../images/rebuild-timing.png), [firmware console crop](../images/rebuild-firmware.png).

## Historical board demo — November 2026

Page 24 of the original technical report (PPTX) reports the following seven tests at 1 MHz. The recorded video is provided as the original MOV file without re-encoding; the 16.5-second frame shows FND 0170 for AA. The full sequence below is sourced from the technical report, not a new test or independent frame-by-frame measurement.

| UART HEX | Decimal | Observed FND |
| --- | ---: | --- |
| 00 | 0 | 0000 |
| 01 | 1 | 0001 |
| 55 | 85 | 0085 |
| 80 | 128 | 0128 |
| AA | 170 | 0170 |
| FF | 255 | 0255 |
| 00 (repeat) | 0 | 0000 |

[Board demo video](../images/board-demo.mov). Board programming/run was not repeated in December. No claim of exhaustive verification or equivalence of the generated bitstream/ELF bytes is made.
