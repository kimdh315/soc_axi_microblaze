/*
 * LCD.h
 *
 *  Created on: 2026. 6. 28.
 *      Author: kccistc
 */

#ifndef SRC_DRIVER_LCD_LCD_H_
#define SRC_DRIVER_LCD_LCD_H_

#include "../../hal/I2C/I2C.h"
#include "../../common/delay/delay.h"
 
// PCF8574 I2C Address (A0=A1=A2=0)
#define LCD_I2C_ADDR    0x27
 
// PCF8574 bit definitions
#define LCD_RS          (1 << 0)    // P0: 0=Command, 1=Data
#define LCD_RW          (1 << 1)    // P1: 0=Write (always 0)
#define LCD_EN          (1 << 2)    // P2: Enable pulse
#define LCD_BL          (1 << 3)    // P3: Backlight
 
// HD44780 Commands
#define LCD_CMD_CLEAR           0x01
#define LCD_CMD_HOME            0x02
#define LCD_CMD_ENTRY_MODE      0x06    // Increment, no shift
#define LCD_CMD_DISPLAY_ON      0x0C    // Display ON, cursor OFF, blink OFF
#define LCD_CMD_DISPLAY_OFF     0x08
#define LCD_CMD_CURSOR_ON       0x0E    // Display ON, cursor ON
#define LCD_CMD_CURSOR_BLINK    0x0F    // Display ON, cursor ON, blink ON
#define LCD_CMD_FUNCTION_4BIT   0x28    // 4-bit, 2 lines, 5x8 font
#define LCD_CMD_SET_DDRAM       0x80    // OR with address
 
// Row start addresses
#define LCD_ROW0_ADDR   0x00
#define LCD_ROW1_ADDR   0x40
 
// Function prototypes
void LCD_Init(I2C_TypeDef *i2c);
void LCD_Clear(I2C_TypeDef *i2c);
void LCD_Home(I2C_TypeDef *i2c);
void LCD_SetCursor(I2C_TypeDef *i2c, uint8_t row, uint8_t col);
void LCD_WriteChar(I2C_TypeDef *i2c, char c);
void LCD_WriteString(I2C_TypeDef *i2c, const char *str);
void LCD_BacklightOn(I2C_TypeDef *i2c);
void LCD_BacklightOff(I2C_TypeDef *i2c);
void LCD_DisplayOn(I2C_TypeDef *i2c);
void LCD_DisplayOff(I2C_TypeDef *i2c);

void IntToStr(uint32_t val, char *buf);

#endif /* SRC_DRIVER_LCD_LCD_H_ */
