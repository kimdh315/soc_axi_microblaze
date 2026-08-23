/*
 * I2C.h
 *
 *  Created on: 2026. 6. 28.
 *      Author: kccistc
 */

#ifndef SRC_HAL_I2C_I2C_H_
#define SRC_HAL_I2C_I2C_H_

#include "xparameters.h"
#include <stdint.h>

typedef struct
{
    volatile uint32_t I2C_CR;
    volatile uint32_t I2C_ADDR;
    volatile uint32_t I2C_TDR;
    volatile uint32_t I2C_RDR;
    volatile uint32_t I2C_SR;
} I2C_TypeDef;


#define I2C0_BASEADDR XPAR_I2C_MASTER_0_S00_AXI_BASEADDR
#define I2C0 (I2C_TypeDef *)I2C0_BASEADDR


void I2C_SetDataNum(I2C_TypeDef *i2c, uint8_t dataNum);
void I2C_EnableInterrupt(I2C_TypeDef *i2c);
void I2C_DisableInterrupt(I2C_TypeDef *i2c);
void I2C_SetStart(I2C_TypeDef *i2c);
void I2C_IsRead(I2C_TypeDef *i2c, uint8_t is_read);
void I2C_SetAddr(I2C_TypeDef *i2c, uint8_t addr);
void I2C_WriteAddr(I2C_TypeDef *i2c, uint8_t addr, uint8_t is_read);
void I2C_WriteTXData(I2C_TypeDef *i2c, uint32_t data);
uint32_t I2C_ReadRXData(I2C_TypeDef *i2c);
uint32_t I2C_GetRXAvailable(I2C_TypeDef *i2c);
uint32_t I2C_GetTRDone(I2C_TypeDef *i2c);
uint32_t I2C_GetTRBusy(I2C_TypeDef *i2c);
void I2C_MasterWrite(I2C_TypeDef *i2c, uint8_t slave_addr, uint8_t dataNum, uint32_t txData);
void I2C_MasterRead(I2C_TypeDef *i2c, uint8_t slave_addr, uint8_t dataNum);


#endif /* SRC_HAL_I2C_I2C_H_ */
