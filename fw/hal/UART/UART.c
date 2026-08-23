/*
 * UART.c
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */


#include "UART.h"


void UART_StartInterrupt(UART_TypeDef *uart)
{
	uart->CR |= 1 << 0;
}

void UART_Transmit(UART_TypeDef *uart, uint8_t data)
{
	if (!(uart->SR & (1 << 0)));
	uart->TDR = (uint32_t)data;
}

uint8_t UART_GetTXData(UART_TypeDef *uart)
{
	return uart->TDR;
}

uint8_t UART_Receive(UART_TypeDef *uart)
{
	//if (!(uart->SR & (1 << 1)));
	return (uint8_t)(uart->RDR);
}

uint8_t UART_RxAvailable(UART_TypeDef *uart)
{
	return uart->SR & (1 << 1);
}
