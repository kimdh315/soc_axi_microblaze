/*
 * interrupt.c
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

#include "interrupt.h"

extern uint8_t uart_rx_data;
uint8_t spi_rx_data;

// Handler of Interrupt Controller
XIntc IntrController;

void TMR_ISR(void *CallbackRef)
{
	incTick();
	FND_Execute();
}

void UART_ISR(void *CallbackRef)
{
	uart_rx_data = UART_Receive(UART0);
}

void SPI_ISR(void *CallbackRef)
{
	spi_rx_data = SPI_Receive(SPI0);
	FND_SetNum((uint32_t)spi_rx_data);     // 이 값으로 덮어쓰기 → FND에 SPI 값 표시
}

void I2C_ISR(void *CallbackRef)
{
	uint32_t i2c_rx_data;
	i2c_rx_data = I2C_ReadRXData(I2C0);
}



int SetupInterruptSystem()
{
    int status;

    // 1. Reset Interrupt Controller
    status = XIntc_Initialize(&IntrController, INTC_DEV_ID);
    if (status != XST_SUCCESS) {
    	return XST_FAILURE;
    }

    // 2-1. TMR_ISR Connect to Intc
    status = XIntc_Connect(&IntrController, TMR_VEC_ID, (XInterruptHandler)TMR_ISR, (void *)0);
    if (status != XST_SUCCESS) {
		return XST_FAILURE;
    }

    // 2-2. UART_ISR Connect to Intc
	status = XIntc_Connect(&IntrController, UART_VEC_ID, (XInterruptHandler)UART_ISR, (void *)0);
	if (status != XST_SUCCESS) {
		return XST_FAILURE;
	}

	// 2-3. SPI_ISR Connect to Intc
	status = XIntc_Connect(&IntrController, SPI_VEC_ID, (XInterruptHandler)SPI_ISR, (void *)0);
	if (status != XST_SUCCESS) {
		return XST_FAILURE;
	}

	// 2-4. I2C_ISR Connect to Intc
	status = XIntc_Connect(&IntrController, I2C_VEC_ID, (XInterruptHandler)I2C_ISR, (void *)0);
	if (status != XST_SUCCESS) {
		return XST_FAILURE;
	}

	// 3. Interrupt Controller ���� (Hardware Mode) - ���� X
	status = XIntc_Start(&IntrController, XIN_REAL_MODE);
	if (status != XST_SUCCESS) {
		return XST_FAILURE;
	}

	// 4. ������ Interrupt ä�� Ȱ��ȭ
	XIntc_Enable(&IntrController, TMR_VEC_ID);
	XIntc_Enable(&IntrController, UART_VEC_ID);
	XIntc_Enable(&IntrController, SPI_VEC_ID);
	XIntc_Enable(&IntrController, I2C_VEC_ID);

	// 5. MicroBlaze�� Exception �ʱ�ȭ �� Ȱ��ȭ - ���� X
	Xil_ExceptionInit();
	Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_INT, (Xil_ExceptionHandler)XIntc_InterruptHandler, &IntrController);
	Xil_ExceptionEnable();

	return XST_SUCCESS;
}
