# Source Provenance & Review

원본 제출 ZIP(`AXI_SPI_FND_Controller_송재경.zip`)에서 24개 소스 및 설정 파일을 선정했습니다. `source_manifest.json`은 원본 상대경로 및 SHA-256을 기록합니다. 선택된 파일의 내용은 그대로 유지하고 폴더만 재구성했습니다. `.gitattributes`로 Git의 자동 줄바꿈 변환을 비활성화하여 원본 바이트 보존을 돕습니다.

- SPI Master는 내용이 동일한 자동 생성 복사본 대신 Custom IP 내부 파일을 사용합니다.
- XDC는 원본 메인 XPR 참조본, AXI TB는 기존 XSim 실행 로그 참조본을 선택했습니다.
- IP `component.xml`의 참조 파일을 상대경로와 함께 보존했습니다.
- `hardware/`는 원본 BD/wrapper 참고본이며, `scripts/spi_design_1_bd.tcl`은 원본 생성 Tcl, `scripts/rebuild_hardware.tcl`은 새 복원 보조 스크립트입니다.
- 캐시·컴파일 결과·BSP·원본 XPR·XSA·bitstream·ELF는 등록하지 않습니다. [빌드 가이드](build.md)로 재생성합니다.
- README, 가이드 및 검증 기록은 원본 기술보고서(PPTX, 2026.11.29, 29쪽), 소스, 2026.12.13 사용자 실행 로그 및 스크린샷을 바탕으로 새로 작성했습니다. 영상은 원본 제출 ZIP에 포함된 MOV 파일을 재인코딩 없이 제공하며, 원본 해상도와 오디오를 유지합니다. 스크린샷은 관련 결과 영역만 잘랐습니다.
- 사용자 환경에서 시뮬레이션 4종, Tcl 프로젝트 복원, 합성·구현, bitstream, XSA, Vitis 펌웨어 빌드까지 확인했습니다. 새 FPGA 실물 동작 검증은 하지 않았습니다.

## Code origin and contribution boundaries

이 저장소는 개인 포트폴리오 프로젝트의 구현·통합·검증 과정을 보여주기 위해 정리한 것입니다. 저장소 안에는 다음 유형의 파일이 함께 포함될 수 있습니다.

1. 프로젝트 수행 중 직접 구현하거나 수정한 RTL, 펌웨어 및 테스트 코드
2. 이전에 직접 설계한 뒤 재사용한 RTL
3. 교육 과정에서 제공·활용한 예제나 템플릿을 바탕으로 한 파일
4. Vivado/Vitis 및 AMD/Xilinx 도구가 생성한 IP·드라이버·하드웨어 구성 파일과 Digilent 보드 제약 파일

README의 Contribution 항목은 프로젝트에서 수행한 구현·재사용·통합 역할을 구분하기 위한 설명입니다. 저장소의 모든 파일이 전부 독자 작성되었다거나, 제3자 구성요소에 대한 권리를 소유한다는 의미는 아닙니다. 현재 `source_manifest.json`은 원본 ZIP 내 경로와 해시를 기록할 뿐, 파일별 저작자나 라이선스를 확정하지 않습니다.

## Attribution and publication

이 저장소는 포트폴리오 검토를 위해 **Public 상태로 공개**되어 있습니다. Public은 GitHub에서 누구나 저장소를 열람할 수 있다는 뜻이며, 저장소에 포함된 모든 소스·자료의 재사용, 수정, 재배포 또는 상업적 이용을 허가하는 라이선스가 아닙니다.

Vivado/Vitis 생성 IP scaffolding, AMD/Xilinx IP 및 드라이버, Digilent 보드 제약 파일, 교육 과정에서 제공되거나 활용된 자료는 각 원권리자의 저작권·라이선스·배포 조건을 따릅니다. 이 문서나 저장소의 공개 설정은 해당 권리를 이전하거나 새로운 사용 허가를 부여하지 않습니다.

저장소에는 별도의 `LICENSE` 파일이 포함되어 있지 않습니다. 따라서 저장소 전체에 대해 포괄적인 오픈소스 사용 허가가 부여된 것으로 해석해서는 안 됩니다. 파일을 재사용·수정·재배포하거나 상업적으로 이용하려는 경우에는 해당 파일의 원본 라이선스와 배포 조건을 확인하고, 필요한 경우 원권리자 또는 교육기관의 허가를 받아야 합니다. 권리나 배포 조건을 확인할 수 없는 자료는 별도 허가 없이 재배포하지 않는 것을 원칙으로 합니다.

원본 기술보고서에서 언급한 Digilent Basys 3 Reference Manual (502-183), AMD Artix-7 DS181, Arm AMBA AXI and ACE Specification IHI 0022H, Analog Devices ADXL362 Data Sheet는 출처 확인을 위해 참조했으며, 해당 문서 전체를 이 저장소에 포함하거나 재배포하지 않습니다.