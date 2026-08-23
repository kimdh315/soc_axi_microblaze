#include "xil_printf.h"
#include "ap/StopWatch/StopWatch.h"
#include "common/Interrupt/Interrupt.h"
#include "hal/TMR/TMR.h"
#include "hal/UART/UART.h"
#include "hal/SPI/SPI.h"
#include "hal/I2C/I2C.h"
#include "driver/Button/Button.h"
#include "driver/LCD/LCD.h"



int main()
{
	TMR_SetPSC(TMR0, 100 - 1);
	TMR_SetARR(TMR0, 1000 - 1);
	TMR_StartInterrupt(TMR0);
	TMR_StartTimer(TMR0);

	UART_StartInterrupt(UART0);

	SPI_SetMode(SPI0, 0, 0, 0);
	SPI_EnableInterrupt(SPI0);

	I2C_EnableInterrupt(I2C0);

	StopWatch_Init();
	SetupInterruptSystem();

	LCD_Init(I2C0);

	extern stopWatch_t stopWatchTimeData;
	uint32_t lcd_prev_time = 0;

	while (1)
	{
		StopWatch_Execute();


		if (Button_GetState(&hbtnLeft) == ACT_RELEASED) {
			UART_Transmit(UART0, 'r');
		}

		if (Button_GetState(&hbtnRight) == ACT_RELEASED) {
			//I2C_MasterRead(I2C0, 0x12, 1);
			SPI_Transmit(SPI0, (uint8_t)stopWatchTimeData.sec);
		}

		// LCD 갱신 (100ms 주기)
        uint32_t cur_time = millis();
        if (cur_time - lcd_prev_time >= 100) {
            lcd_prev_time = cur_time;

            //  "  StopWatch     "
            //  "  12:34.56      "
            char line[17] = "  00:00.00      ";
            //    MM:SS.mm

            PutDigit2(&line[2], stopWatchTimeData.min);
            PutDigit2(&line[5], stopWatchTimeData.sec);
            PutDigit2(&line[8], stopWatchTimeData.msec);

            LCD_SetCursor(I2C0, 0, 0);
            LCD_WriteString(I2C0, "   StopWatch    ");
            LCD_SetCursor(I2C0, 1, 0);
            LCD_WriteString(I2C0, line);
        }
	}
	return 0;
}
