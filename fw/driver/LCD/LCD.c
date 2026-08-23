/*
 * LCD.c
 *
 *  Created on: 2026. 6. 28.
 *      Author: kccistc
 */


#include "LCD.h"
 
static uint8_t _backlight = LCD_BL;   // 백라이트 기본 ON
 
static void LCD_I2C_Write(I2C_TypeDef *i2c, uint8_t data)
{
    while (I2C_GetTRBusy(i2c));   // 이전 트랜잭션 완료 대기
    I2C_MasterWrite(i2c, LCD_I2C_ADDR, 0, (uint32_t)data);
}
 
static void LCD_SendNibble(I2C_TypeDef *i2c, uint8_t value)
{
    LCD_I2C_Write(i2c, value | LCD_EN);    // EN=1
    LCD_I2C_Write(i2c, value & ~LCD_EN);   // EN=0 (falling edge → latch)
}
 
static void LCD_SendByte(I2C_TypeDef *i2c, uint8_t data, uint8_t rs)
{
    uint8_t flags = rs | _backlight;   // RS + Backlight
 
    // 상위 니블 (D7~D4)
    uint8_t high = (data & 0xF0) | flags;
    LCD_SendNibble(i2c, high);
 
    // 하위 니블 (D3~D0 → P7~P4에 매핑)
    uint8_t low = ((data << 4) & 0xF0) | flags;
    LCD_SendNibble(i2c, low);
}
 
static void LCD_SendCommand(I2C_TypeDef *i2c, uint8_t cmd)
{
    LCD_SendByte(i2c, cmd, 0);
}
 
static void LCD_SendData(I2C_TypeDef *i2c, uint8_t data)
{
    LCD_SendByte(i2c, data, LCD_RS);
}
 
void LCD_Init(I2C_TypeDef *i2c)
{
    // Power-on 안정화 대기
    delay_ms(50);
 

    LCD_SendNibble(i2c, 0x30 | _backlight);    // Function set: 8-bit
    delay_ms(5);
    LCD_SendNibble(i2c, 0x30 | _backlight);    // 반복
    delay_ms(1);
    LCD_SendNibble(i2c, 0x30 | _backlight);    // 반복
    delay_ms(1);
 

    LCD_SendNibble(i2c, 0x20 | _backlight);    // Function set: 4-bit
    delay_ms(1);
 

    LCD_SendCommand(i2c, LCD_CMD_FUNCTION_4BIT);   // 0x28: 4-bit, 2줄, 5x8
    delay_ms(1);
 
    LCD_SendCommand(i2c, LCD_CMD_DISPLAY_ON);      // 0x0C: 화면 ON, 커서 OFF
    delay_ms(1);
 
    LCD_SendCommand(i2c, LCD_CMD_CLEAR);           // 0x01: 화면 클리어
    delay_ms(2);
 
    LCD_SendCommand(i2c, LCD_CMD_ENTRY_MODE);      // 0x06: 커서 오른쪽 이동
    delay_ms(1);
}
 
void LCD_Clear(I2C_TypeDef *i2c)
{
    LCD_SendCommand(i2c, LCD_CMD_CLEAR);
    delay_ms(2);   // Clear 명령은 1.52ms 필요
}
 
void LCD_Home(I2C_TypeDef *i2c)
{
    LCD_SendCommand(i2c, LCD_CMD_HOME);
    delay_ms(2);
}
 
void LCD_SetCursor(I2C_TypeDef *i2c, uint8_t row, uint8_t col)
{
    uint8_t addr = (row == 0) ? LCD_ROW0_ADDR : LCD_ROW1_ADDR;
    LCD_SendCommand(i2c, LCD_CMD_SET_DDRAM | (addr + col));
}
 
void LCD_WriteChar(I2C_TypeDef *i2c, char c)
{
    LCD_SendData(i2c, (uint8_t)c);
}
 
void LCD_WriteString(I2C_TypeDef *i2c, const char *str)
{
    while (*str) {
        LCD_WriteChar(i2c, *str++);
    }
}
 
void LCD_BacklightOn(I2C_TypeDef *i2c)
{
    _backlight = LCD_BL;
    LCD_I2C_Write(i2c, _backlight);
}
 
void LCD_BacklightOff(I2C_TypeDef *i2c)
{
    _backlight = 0;
    LCD_I2C_Write(i2c, _backlight);
}
 
void LCD_DisplayOn(I2C_TypeDef *i2c)
{
    LCD_SendCommand(i2c, LCD_CMD_DISPLAY_ON);
}
 
void LCD_DisplayOff(I2C_TypeDef *i2c)
{
    LCD_SendCommand(i2c, LCD_CMD_DISPLAY_OFF);
}

void IntToStr(uint32_t val, char *buf)
{
    int i = 0;
    char tmp[11];

    if (val == 0) {
        buf[0] = '0';
        buf[1] = '\0';
        return;
    }
    while (val > 0) {
        tmp[i++] = '0' + (val % 10);
        val /= 10;
    }
    int j;
    for (j = 0; j < i; j++) {
        buf[j] = tmp[i - 1 - j];  // 뒤집기
    }
    buf[j] = '\0';
}