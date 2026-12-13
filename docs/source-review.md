# Source Provenance & Review

원본 제출 ZIP(`AXI_SPI_FND_Controller_송재경.zip`)에서 24개 소스 및 설정 파일을 선정했습니다. `source_manifest.json`은 원본 상대경로 및 SHA-256을 기록합니다. 선택된 파일의 내용은 그대로 유지하고 폴더만 재구성했습니다. `.gitattributes`로 Git의 자동 줄바꿈 변환을 비활성화하여 원본 바이트 보존을 돕습니다.

- SPI Master는 내용이 동일한 자동 생성 복사본 대신 Custom IP 내부 파일을 사용합니다.
- XDC는 원본 메인 XPR 참조본, AXI TB는 기존 XSim 실행 로그 참조본을 선택했습니다.
- IP `component.xml`의 참조 파일을 상대경로와 함께 보존했습니다.
- `hardware/`는 원본 BD/wrapper 참고본이며, `scripts/spi_design_1_bd.tcl`은 원본 생성 Tcl, `scripts/rebuild_hardware.tcl`은 새 복원 보조 스크립트입니다.
- 캐시·컴파일 결과·BSP·원본 XPR·XSA·bitstream·ELF는 등록하지 않습니다. [빌드 가이드](build.md)로 재생성합니다.
- README, 가이드 및 검증 기록은 원본 발표자료(2026.11.29, 29 slides), 소스, 2026.12.13 사용자 실행 로그 및 스크린샷을 바탕으로 새로 작성했습니다. 영상은 원본 MOV의 영상 스트림을 무음 MP4로 변환한 것입니다. 스크린샷은 관련 결과 영역만 잘랐습니다.
- 사용자 환경에서 시뮬레이션 4종, Tcl 프로젝트 복원, 합성·구현, bitstream, XSA, Vitis 펌웨어 빌드까지 확인했습니다. 새 FPGA 실물 동작 검증은 하지 않았습니다.

## Attribution and publication

Vivado-generated IP scaffolding, AMD/Xilinx IP, Digilent board constraints and any training material remain subject to their respective rights and terms. Keep the repository private until publication rights for all included files are confirmed. No new license is granted by this documentation. The original slides refer to Digilent Basys 3 Reference Manual (502-183), AMD Artix-7 DS181, Arm AMBA AXI and ACE Specification IHI 0022H, and Analog Devices ADXL362 Data Sheet. These references are not redistributed here.
