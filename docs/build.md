# Build & Reproduction Guide

검증 환경: Windows, Vivado/Vitis 2020.2, Digilent Basys 3 board part `digilentinc.com:basys3:part0:1.2`. 아래 절차는 2026-12-13에 실행한 명령 및 GUI 작업을 기반으로 정리했습니다. 전체 자동화 스크립트는 아니며, 실제 보드 연결은 빌드에 필요하지 않습니다.

## 1. XSim

프로젝트 루트에서 Windows CMD를 열고 `where xvlog`로 도구 경로를 확인합니다. 각 코드 블록은 프로젝트 루트에서 시작합니다. 오류가 발생하면 이후 명령을 진행하지 않습니다. 기존 `build` 디렉터리가 있으면 필요에 따라 다른 이름의 새 검증 폴더를 사용합니다.

### AXI SPI loopback

```cmd
mkdir build\axi_spi
cd build\axi_spi
xvlog -sv ../../ip_repo/spi_1.0/src/spi_master.v ../../ip_repo/spi_1.0/hdl/spi_v1_0_S00_AXI.v ../../ip_repo/spi_1.0/hdl/spi_v1_0.v ../../tb/tb_axi_spi.sv
xelab tb_axi_spi -s axi_spi_sim
xsim axi_spi_sim -runall
cd ..\..
```

Expected: 4 PASS lines, `ALL TEST PASS`, no fatal/error.

### SPI Master–Slave

```cmd
mkdir build\spi_master_slave
cd build\spi_master_slave
xvlog -sv ../../ip_repo/spi_1.0/src/spi_master.v ../../rtl/spi_slave.v ../../tb/tb_spi_master_slave.sv
xelab tb_spi_master_slave -s spi_master_slave_sim
xsim spi_master_slave_sim -runall
cd ..\..
```

Expected: 4 PASS lines; check for errors in addition to normal completion.

### SPI FND Controller

```cmd
mkdir build\spi_fnd
cd build\spi_fnd
xvlog -sv ../../ip_repo/spi_1.0/src/spi_master.v ../../rtl/spi_slave.v ../../rtl/fnd_controller.v ../../rtl/spi_fnd_controller.v ../../tb/tb_spi_fnd_controller.sv
xelab tb_spi_fnd_controller -s spi_fnd_sim
xsim spi_fnd_sim -runall
cd ..\..
```

Expected: AA/55/FF and the COM/SEG patterns documented in [verification.md](results/verification.md). The TB checks RX automatically; FND decoding is checked against the log.

### SPI Master standalone

```cmd
mkdir build\spi_master
cd build\spi_master
xvlog -sv ../../ip_repo/spi_1.0/src/spi_master.v ../../tb/tb_spi_master.sv
xelab tb_spi_master -s spi_master_sim
echo run 20 us>run_master.tcl
echo quit>>run_master.tcl
xsim spi_master_sim -tclbatch run_master.tcl
cd ..\..
```

Expected: `$finish` around 4425 ns. No self-checking data comparator in this original TB.

## 2. Restore Vivado project

```cmd
mkdir build
vivado -mode batch -source scripts/rebuild_hardware.tcl -log build/rebuild_hardware.log -journal build/rebuild_hardware.jou
vivado build/vivado_rebuild/axi_spi_fnd_rebuild.xpr
```

Expected: `RESTORE_PROJECT_PASS`. The script checks version/board files, creates the project, restores BD, generates IP and wrapper, adds constraints and selects the top. It refuses to overwrite an existing `build/vivado_rebuild`; rename that directory before running again. If Windows path-length warnings cause failures, use a short project path such as `D:\fpga-axi-spi-fnd`.

1. In Vivado: Run Synthesis → Run Implementation → Generate Bitstream.
2. Check Timing Summary; inspect DRC and warnings separately.
3. File → Export → Export Hardware → Include bitstream → save `spi_design_1_wrapper.xsa` under `build/vivado_rebuild/`.

The archived `hardware/` BD and wrapper are for reference; the restoration script regenerates them from Tcl. Do not add both wrappers to one project.

## 3. Vitis firmware build

1. Tools → Launch Vitis IDE. Create/select a new `build/vitis_workspace`.
2. Create Application Project; create a new platform from `build/vivado_rebuild/spi_design_1_wrapper.xsa`.
3. Set application `axi_spi_fnd`, system `axi_spi_fnd_system`, processor `microblaze_0`, standalone domain `standalone_microblaze_0`, 32-bit, Empty Application template.
4. Copy `firmware/main.c` and `firmware/lscript.ld` into the application `src/` folder; replace its generated linker script. Use the platform-generated BSP. UARTLite is at `0x40600000`; verify BSP stdout selection if testing serial output later.
5. Build Project (Debug). The MicroBlaze compiler and linker should produce `axi_spi_fnd.elf` and report `Build Finished`.

The application was built successfully on 2026-12-13. The ELF is not shipped; build outputs are excluded from Git. Programming the board and running the firmware were not repeated during this validation.

## 4. Original hardware demo (reference)

The original board setup connects JB1–4 to JC1–4 as described in the main README. UART uses 9600 baud, 8N1, and raw HEX bytes (not ASCII hex strings). BRR=49 selects 1 MHz. Only use the original hardware wiring and verified voltage levels. The prior demo is historical evidence, not a new hardware test of the reconstructed bitstream.
