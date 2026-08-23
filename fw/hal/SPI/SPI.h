/*
 * SPI.h
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

#ifndef SRC_HAL_SPI_SPI_H_
#define SRC_HAL_SPI_SPI_H_


#include <stdint.h>
#include "xparameters.h"


typedef struct {
    uint32_t SPI_CR;
    uint32_t SPI_TDR;
    uint32_t SPI_RDR;
    uint32_t SPI_SR;
} SPI_TypeDef;

#define SPI0_BASEADDR XPAR_SPI_MASTER_0_S00_AXI_BASEADDR
#define SPI0 (SPI_TypeDef *)SPI0_BASEADDR


void SPI_EnableInterrupt(SPI_TypeDef *spi);
void SPI_DisableInterrupt(SPI_TypeDef *spi);
void SPI_SetFreq(SPI_TypeDef *spi, uint8_t clk_div);
void SPI_SetCPHA(SPI_TypeDef *spi, uint8_t cpha);
void SPI_SetCPOL(SPI_TypeDef *spi, uint8_t cpol);
void SPI_SetMode(SPI_TypeDef *spi, uint8_t clk_div, uint8_t cpha, uint8_t cpol);
uint8_t SPI_IsBusy(SPI_TypeDef *spi);
uint8_t SPI_RXAvailable(SPI_TypeDef *spi);
void SPI_Transmit(SPI_TypeDef *spi, uint8_t tx_data);
uint8_t SPI_Receive(SPI_TypeDef *spi);



#endif /* SRC_HAL_SPI_SPI_H_ */
