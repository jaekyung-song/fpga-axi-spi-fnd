/*
 * main.c
 *
 *  Created on: 2026. 11. 28.
 *      Author: Moly
 */

#include "xparameters.h"
#include "xil_printf.h"
#include "xuartlite_l.h"
#include <stdint.h>

typedef struct {
    uint32_t SR;
    uint32_t TDR;
    uint32_t RDR;
    uint32_t BRR;
} SPI_TypeDef;

#define SPI_BASEADDR  0x44A00000
#define UART_BASEADDR 0x40600000

#define SPI ((volatile SPI_TypeDef *)SPI_BASEADDR)

int main(void)
{
    uint8_t tx_data;

    SPI->BRR = 49;

    xil_printf("AXI SPI FND Controller\r\n");

    while (1)
    {
        tx_data = XUartLite_RecvByte(UART_BASEADDR);

        while (SPI->SR & 0x01);

        SPI->TDR = tx_data;

        while (SPI->SR & 0x01);

        while (!(SPI->SR & 0x02));

        (void)SPI->RDR;

        xil_printf("SPI TX : 0x%02X, FND : %04d\r\n", tx_data, tx_data);
    }

    return 0;
}
