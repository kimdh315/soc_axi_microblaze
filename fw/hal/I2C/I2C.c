/*
 * I2C.c
 *
 *  Created on: 2026. 6. 28.
 *      Author: kccistc
 */


#include "I2C.h"


void I2C_SetDataNum(I2C_TypeDef *i2c, uint8_t dataNum)
{
    uint32_t tmp = i2c->I2C_CR & ~(0x3 << 1);
    i2c->I2C_CR = tmp | ((dataNum & 0x3) << 1);
}

void I2C_EnableInterrupt(I2C_TypeDef *i2c)
{
    i2c->I2C_CR |= (1 << 3);
}

void I2C_DisableInterrupt(I2C_TypeDef *i2c)
{
    i2c->I2C_CR &= ~(1 << 3);
}

void I2C_SetStart(I2C_TypeDef *i2c)
{
    i2c->I2C_CR |= (1 << 0);
}


void I2C_IsRead(I2C_TypeDef *i2c, uint8_t is_read)
{
    i2c->I2C_ADDR = (i2c->I2C_ADDR & ~(1 << 7)) | ((is_read & 1) << 7);
}

void I2C_SetAddr(I2C_TypeDef *i2c, uint8_t addr)
{
    i2c->I2C_ADDR = (i2c->I2C_ADDR & ~0x7F) | (addr & 0x7F);
}

void I2C_WriteAddr(I2C_TypeDef *i2c, uint8_t addr, uint8_t is_read)
{
    I2C_IsRead(i2c, is_read);
    I2C_SetAddr(i2c, addr);
}


void I2C_WriteTXData(I2C_TypeDef *i2c, uint32_t data)
{
    i2c->I2C_TDR = data;
}


uint32_t I2C_ReadRXData(I2C_TypeDef *i2c)
{
    return i2c->I2C_RDR;
}

uint32_t I2C_GetRXAvailable(I2C_TypeDef *i2c)
{
    return i2c->I2C_SR & (1 << 2);
}

uint32_t I2C_GetTRDone(I2C_TypeDef *i2c)
{
    return i2c->I2C_SR & (1 << 1);
}

uint32_t I2C_GetTRBusy(I2C_TypeDef *i2c)
{
    return i2c->I2C_SR & (1 << 0);
}


void I2C_MasterWrite(I2C_TypeDef *i2c, uint8_t slave_addr, uint8_t dataNum, uint32_t txData)
{
    while (I2C_GetTRBusy(i2c));
    I2C_WriteAddr(i2c, slave_addr, 0);
    I2C_WriteTXData(i2c, txData);
    I2C_SetDataNum(i2c, dataNum);
    I2C_SetStart(i2c);
}


void I2C_MasterRead(I2C_TypeDef *i2c, uint8_t slave_addr, uint8_t dataNum)
{
    I2C_WriteAddr(i2c, slave_addr, 1);
    I2C_SetDataNum(i2c, dataNum);
    I2C_SetStart(i2c);
}