/*
 * interrupt.h
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

#ifndef SRC_COMMON_INTERRUPT_INTERRUPT_H_
#define SRC_COMMON_INTERRUPT_INTERRUPT_H_

#include "xparameters.h"
#include "xintc.h"
#include "xil_exception.h"

#include "../delay/delay.h"
#include "../../driver/FND/FND.h"
#include "../../driver/LCD/LCD.h"
#include "../../hal/UART/UART.h"
#include "../../hal/SPI/SPI.h"
#include "../../hal/I2C/I2C.h"


#define INTC_DEV_ID XPAR_INTC_0_DEVICE_ID
#define TMR_VEC_ID XPAR_INTC_0_TIMER_0_VEC_ID
#define UART_VEC_ID XPAR_INTC_0_UART_0_VEC_ID
#define SPI_VEC_ID XPAR_INTC_0_SPI_MASTER_0_VEC_ID
#define I2C_VEC_ID XPAR_INTC_0_I2C_MASTER_0_VEC_ID

void TMR_ISR(void *CallbackRef);
void UART_ISR(void *CallbackRef);
void SPI_ISR(void *CallbackRef);
void I2C_ISR(void *CallbackRef);

int SetupInterruptSystem();

#endif /* SRC_COMMON_INTERRUPT_INTERRUPT_H_ */
