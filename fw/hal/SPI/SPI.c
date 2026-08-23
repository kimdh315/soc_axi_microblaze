/*
 * SPI.c
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

 
#include "SPI.h"


void SPI_EnableInterrupt(SPI_TypeDef *spi)
{
    spi->SPI_CR |= (1 << 10);
}

void SPI_DisableInterrupt(SPI_TypeDef *spi)
{
    spi->SPI_CR &= ~(1 << 10);
}

void SPI_SetFreq(SPI_TypeDef *spi, uint8_t clk_div)
{
    spi->SPI_CR &= ~(0xff << 2);
    spi->SPI_CR |= (clk_div << 2);
}

void SPI_SetCPHA(SPI_TypeDef *spi, uint8_t cpha)
{
    if (cpha > 1) return;
    spi->SPI_CR &= ~(1 << 1);
    spi->SPI_CR |= (cpha << 1);
}

void SPI_SetCPOL(SPI_TypeDef *spi, uint8_t cpol)
{
    if (cpol > 1) return;
    spi->SPI_CR &= ~(1 << 0);
    spi->SPI_CR |= (cpol << 0);
}

void SPI_SetMode(SPI_TypeDef *spi, uint8_t clk_div, uint8_t cpha, uint8_t cpol)
{
    SPI_SetCPOL(spi, cpol);
    SPI_SetCPHA(spi, cpha);
    SPI_SetFreq(spi, clk_div);
}

uint8_t SPI_IsBusy(SPI_TypeDef *spi)
{
    return ((spi->SPI_SR) & (1 << 0));
}

uint8_t SPI_RXAvailable(SPI_TypeDef *spi)
{
    return ((spi->SPI_SR) & (1 << 1));
}

void SPI_Transmit(SPI_TypeDef *spi, uint8_t tx_data)
{
    if (SPI_IsBusy(spi)) return;
    spi->SPI_TDR = (uint32_t)tx_data;
}

uint8_t SPI_Receive(SPI_TypeDef *spi)
{
    return (uint8_t)spi->SPI_RDR;
}