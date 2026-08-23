/*
 * UART.h
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

#ifndef SRC_HAL_UART_UART_H_
#define SRC_HAL_UART_UART_H_

#include <stdint.h>
#include "xparameters.h"

typedef struct {
	uint32_t SR;
	uint32_t TDR;
	uint32_t RDR;
	uint32_t CR;
} UART_TypeDef;

#define UART0_BASEADDR XPAR_UART_0_S00_AXI_BASEADDR
#define UART0 (UART_TypeDef *)UART0_BASEADDR

void UART_StartInterrupt(UART_TypeDef *uart);
void UART_Transmit(UART_TypeDef *uart, uint8_t data);
uint8_t UART_Receive(UART_TypeDef *uart);
uint8_t UART_RxAvailable(UART_TypeDef *uart);
uint8_t UART_GetTXData(UART_TypeDef *uart);


#endif /* SRC_HAL_UART_UART_H_ */
