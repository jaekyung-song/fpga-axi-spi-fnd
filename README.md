# AXI SPI FND Controller

**AXI SPI 기반 FND 제어 시스템 · FPGA Hardware–Software Co-Design**

Basys 3에서 UART로 입력한 1바이트(0–255)를 MicroBlaze와 AXI4-Lite SPI Custom IP를 통해 전송하고, 수신 데이터를 4자리 FND에 10진수(0000–0255)로 표시하는 개인 프로젝트입니다.

`Basys 3` · `MicroBlaze` · `AXI4-Lite` · `SPI` · `Verilog / SystemVerilog` · `C`

**개발 기간:** 2026.11.25–2026.11.28 · 개인 프로젝트 · Vivado / Vitis 2020.2

[실물 시연](#1-demo) · [개인 기여도](#2-contribution) · [시스템 설계](#4-system-architecture) · [검증 결과](#6-verification--results) · [빌드 가이드](docs/build.md)

| FPGA 실물 검증 | SPI Master–Slave | AXI SPI 루프백 |
| :---: | :---: | :---: |
| **7/7** 표시 일치 | **4/4** PASS | **4/4** PASS |
| 11월 · 1 MHz | 12월 · 1 MHz 및 10 MHz | 12월 · 1 MHz 및 10 MHz |

**핵심 설계 판단:** TDR 쓰기 직후 BUSY 상태 공백을 방지하는 AXI 레지스터 로직과 SPI Slave·MicroBlaze 펌웨어 통합.

**핵심 코드:** [SPI Slave](rtl/spi_slave.v) · [AXI 레지스터](ip_repo/spi_1.0/hdl/spi_v1_0_S00_AXI.v) · [C 펌웨어](firmware/main.c)

**Notion:** [프로젝트 상세 및 PDF](https://slender-abacus-67e.notion.site/4315d7e0a4f0812db0f2fcc60599911e) · [전체 포트폴리오](https://slender-abacus-67e.notion.site/Engineering-Portfolio-4315d7e0a4f0806fae59e16c27ac04a9)  
**검증 자료:** [상세 기록](docs/results/verification.md) · [빌드 가이드](docs/build.md)

## 1. Demo

[![Basys 3 — UART 0xAA 입력, FND 0170 표시](docs/images/board-demo-aa.jpg)](docs/images/board-demo.mov)

**[실물 시연 영상 보기 (MOV 원본 · 약 24초)](docs/images/board-demo.mov)**

2026년 11월 실물 시연에서 발췌한 화면입니다. 영상은 촬영 원본 MOV 파일을 재인코딩 없이 제공합니다. 브라우저에서 재생되지 않을 경우 원본 파일을 내려받아 확인할 수 있습니다.

## 2. Contribution

| 구분 | 구현 및 담당 내용 |
| --- | --- |
| **직접 구현** | [SPI Slave RTL](rtl/spi_slave.v), [SPI-FND 통합 RTL](rtl/spi_fnd_controller.v), [AXI SPI 레지스터 제어](ip_repo/spi_1.0/hdl/spi_v1_0_S00_AXI.v), [MicroBlaze C 펌웨어](firmware/main.c) |
| **이전 직접 설계 후 재사용** | [SPI Master](ip_repo/spi_1.0/src/spi_master.v), [FND 구동 RTL](rtl/fnd_controller.v) |
| **IP 활용 및 통합** | AMD/Xilinx MicroBlaze, AXI UARTLite, AXI Interconnect 및 클럭·리셋 IP |
| **검증** | [SystemVerilog 테스트벤치](tb/), XSim, FPGA 실물 배선 및 표시 결과 비교 |

제공 IP 자체를 독자 설계한 것으로 주장하지 않습니다. 상세 구분은 [소스 출처 및 검토](docs/source-review.md)를 참고해 주세요.

## 3. Development Environment

| 항목 | 사양 |
| --- | --- |
| FPGA | Digilent Basys 3 / Artix-7 XC7A35T-1CPG236-1 |
| Toolchain | Vivado 2020.2, Vitis 2020.2, XSim |
| Language | Verilog HDL, SystemVerilog, C |
| CPU / Clock | MicroBlaze, 128 KB local BRAM / 100 MHz |
| UART | 9600 bps, 8N1 |
| AXI | AXI4-Lite, 32-bit data, 4-bit local address |
| SPI | Mode 0 (CPOL=0, CPHA=0), 8-bit, MSB first |
| FND | 4-digit seven-segment, active-low COM / SEG |

## 4. System Architecture

```mermaid
flowchart LR
    PC[PC / UART terminal]
    subgraph FPGA[Basys 3 FPGA]
        UART[AXI UARTLite]
        AXI[AXI Interconnect]
        CPU[MicroBlaze / C]
        subgraph IP[AXI SPI Custom IP]
            REG[SR / TDR / RDR / BRR]
            M[SPI Master]
            REG <--> M
        end
        S[SPI Slave]
        F[FND Controller]
        DISP[4-digit FND]
        CPU <--> AXI
        AXI <--> UART
        AXI <--> REG
        S -->|8-bit RX| F -->|COM / SEG| DISP
    end
    PC <-->|USB UART| UART
    M -->|JB to JC: SCLK / MOSI / SS_N| S
    S -->|JC to JB: MISO| M
```

SPI Master와 Slave는 동일 FPGA 내부에 구현하되, 신호는 보드 외부의 JB–JC 점퍼 4개를 통해 연결합니다. 통합 시스템에서 Slave의 송신 데이터는 `0x00`으로 고정되므로 MISO 수신값 자체는 FND 표시 성공을 보증하지 않습니다.

| Signal | Master (JB) | Slave (JC) | Direction |
| --- | --- | --- | --- |
| SCLK | JB1 / A14 | JC1 / K17 | Master → Slave |
| MOSI | JB2 / A16 | JC2 / M18 | Master → Slave |
| MISO | JB3 / B15 | JC3 / N17 | Slave → Master |
| SS_N | JB4 / B16 | JC4 / P18 | Master → Slave |

## 5. RTL & Firmware

### SPI / FND

- Master와 Slave는 `IDLE → START → DATA → STOP` 상태로 8비트 프레임을 처리합니다.
- Mode 0의 상승 에지 수신, 하강 에지 송신 규칙을 적용합니다. Slave의 SCLK·SS_N·MOSI 입력을 2단 동기화하고 SCLK의 상승·하강 에지를 검출합니다.
- SCLK = 100 MHz / (2 × (BRR + 1)). BRR 49는 1 MHz, BRR 4는 10 MHz입니다.
- Slave 수신값을 FND 구동기에 전달하고, 자리 분리·MUX·세그먼트 디코딩으로 4자리 10진수 표시를 구현합니다.

### AXI SPI register map

SPI base address: `0x44A00000` · UARTLite base address: `0x40600000`.

| Register | Offset | Access | Description |
| --- | --- | --- | --- |
| SR | `0x00` | R | bit 0 BUSY (`w_busy OR tx_start`), bit 1 RX_FLAG |
| TDR | `0x04` | R/W | TX byte; idle 상태에서 하위 바이트 쓰기로 전송 시작 |
| RDR | `0x08` | R | RX byte; 읽으면 RX_FLAG clear |
| BRR | `0x0C` | R/W | Clock divider, reset 49 |

> **핵심 설계 판단 — BUSY 상태 공백 방지**  
> SR의 BUSY를 `w_busy | tx_start`로 구성하여 TDR 쓰기 이후 SPI Master의 busy가 활성화되기 전까지 발생할 수 있는 상태 공백을 방지했습니다. 수신 완료 시 RDR과 RX_FLAG를 갱신하고 RDR 읽기로 플래그를 해제합니다.

### MicroBlaze firmware

`firmware/main.c`는 UART에서 수신한 바이트를 TDR에 기록하고, BUSY 해제와 RX_FLAG 설정을 기다린 뒤 RDR을 읽습니다. UART 콘솔의 FND 값은 TX에서 계산한 예상값이며, 실제 표시 검증은 FND 출력과 실물 영상으로 수행했습니다.

```mermaid
flowchart TD
    A[BRR = 49] --> B[Receive UART byte]
    B --> C[Wait until BUSY = 0]
    C --> D[Write TDR]
    D --> E[Wait until BUSY = 0]
    E --> F[Wait until RX_FLAG = 1]
    F --> G[Read RDR / clear flag]
    G --> H[Print TX and expected FND]
    H --> B
```

## 6. Verification & Results

2026년 12월 13일, 정리된 소스에서 Vivado/Vitis 2020.2로 시뮬레이션과 하드웨어·펌웨어 재빌드를 수행했습니다.

| Verification | Result | Scope |
| --- | --- | --- |
| AXI SPI loopback | 4/4 PASS | 1 MHz / 10 MHz, 레지스터 및 RX_FLAG 확인 |
| SPI Master–Slave | 4/4 PASS | 1 MHz / 10 MHz, 양방향 RX 비교 |
| SPI–FND | 3/3 RX 일치 | 1 MHz, COM/SEG 12개 로그 대조 |
| SPI Master standalone | 정상 종료 | 자동 비교 없는 테스트벤치 |
| Block Design restoration | PASS | Tcl 복원 및 IP output generation |
| Synthesis / Implementation | 완료 | 사용자 지정 timing constraints 충족 |
| Bitstream / XSA | 생성 완료 | 복원된 하드웨어 프로젝트 |
| Vitis | Build Finished | MicroBlaze ELF 생성 |

### Timing & Firmware Build

![Rebuild timing summary](docs/images/rebuild-timing.png)

| WNS | TNS | WHS | THS | Failing endpoints |
| ---: | ---: | ---: | ---: | ---: |
| +0.780 ns | 0.000 ns | +0.046 ns | 0.000 ns | 0 |

![Vitis firmware build](docs/images/rebuild-firmware.png)

재빌드 ELF의 `text/data/bss`는 각각 5,320 / 268 / 3,108 bytes입니다.

> **검증 범위:** 실물 테스트 7건은 11월 기존 시연 기록입니다. 12월에는 시뮬레이션 및 재빌드를 수행했으며, 보드 재프로그램 및 실물 재검증은 수행하지 않았습니다.

상세 테스트 데이터와 확인 범위: [Verification record](docs/results/verification.md).

## 7. Troubleshooting

| 문제 | 원인 및 해결 |
| --- | --- |
| SPI 루프백 MOSI/MISO가 X 또는 Hi-Z로 표시 | 실제 연결선 `w_loop`를 관찰하고 AXI TB의 MOSI–MISO 루프백 연결 확인 |
| XSim module resolution 오류 | 기존 프로젝트에서 Verilog/SystemVerilog 라이브러리 설정을 `xil_defaultlib`로 통일 |
| FPGA 프로그램 후 UART COM 포트 미생성 | USB Serial Converter B의 Load VCP 활성화 후 USB 재연결; JTAG용 A 유지 |

위 항목은 11월 기술보고서에 기록된 해결 과정입니다.

## 8. Build & Reproduce

[실행 및 복원 가이드](docs/build.md)에 XSim 명령, Vivado Tcl 복원, Bitstream/XSA 생성 및 Vitis 펌웨어 빌드 순서를 정리했습니다. Vivado/Vitis 2020.2와 Basys 3 board files(1.2)가 필요합니다.

```text
fpga-axi-spi-fnd/
├── rtl/         # SPI Slave, FND 및 통합 RTL
├── ip_repo/     # SPI Master를 포함한 AXI SPI Custom IP
├── hardware/    # 원본 Block Design 및 wrapper 참고본
├── firmware/    # MicroBlaze C 및 linker script
├── tb/          # SystemVerilog TB 4종
├── constraints/ # Basys 3 XDC
├── scripts/     # Vivado Tcl 복원 스크립트
└── docs/        # 시연 영상, 결과, 빌드 가이드 및 출처
```

## 9. Limitations & Next Steps

- 실제 FPGA 보드 동작은 1 MHz에서 7개 시연 사례로 확인했습니다. 10 MHz는 시뮬레이션 범위이며 외부 Pmod 타이밍을 별도 계측하지 않았습니다.
- AXI 테스트는 지정 시나리오에 한정되며 전체 프로토콜 적합성, 256개 입력 전수 검사, 장시간 반복 전송은 미검증입니다.
- 펌웨어의 폴링 루프에는 타임아웃이 없습니다. 오류 대응과 다중 바이트 처리 등을 후속 개선 과제로 남깁니다.

## 10. Source & Attribution

이 저장소는 포트폴리오 검토를 위해 **Public으로 공개**되어 있습니다. 다만 GitHub의 Public 설정은 저장소 내용을 열람할 수 있게 하는 접근 설정이며, 포함된 모든 파일의 재사용·재배포를 허가하는 라이선스가 아닙니다.

프로젝트 소스에는 직접 구현·수정한 부분, 이전에 직접 설계해 재사용한 부분, 교육 과정에서 활용한 자료 및 AMD/Xilinx·Digilent 도구에서 제공되거나 생성된 구성요소가 함께 포함될 수 있습니다. 각 항목의 구분과 출처 검토 내용은 [Source Provenance & Review](docs/source-review.md)를 참고해 주세요. 모든 파일이 전부 독자 작성되었다고 주장하지 않습니다.

이 저장소에는 별도의 포괄적 사용 허가를 부여하는 `LICENSE` 파일이 포함되어 있지 않습니다. 교육 자료, 제공 IP, 생성된 IP 구성요소, 보드 제약 파일 및 기타 제3자 자료는 각 원권리자의 라이선스와 배포 조건을 따릅니다. 파일을 재사용·수정·재배포하거나 상업적으로 이용하기 전에는 해당 파일의 라이선스와 필요한 권한을 별도로 확인해야 합니다. 권리 또는 배포 조건이 확인되지 않은 자료에 대해서는 이 저장소가 별도 사용 권한을 부여하지 않습니다.

원본 기술보고서와 관련 표준 문서는 출처 확인을 위해 참조했으며, 해당 문서 전체를 이 저장소에 재배포하지 않습니다.
