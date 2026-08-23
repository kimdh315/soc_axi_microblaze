#ifndef SRC_HAL_GPIO_GPIO_H_
#define SRC_HAL_GPIO_GPIO_H_

#include "xparameters.h"
#include <stdint.h>


// Structure
typedef struct {
	uint32_t CR;
	uint32_t IDR;
	uint32_t ODR;
} GPIO_TypeDef;

// Base Address Define
#define GPIOA_BASE_ADDR XPAR_GPIOA_S00_AXI_BASEADDR
#define GPIOB_BASE_ADDR XPAR_GPIOB_S00_AXI_BASEADDR
#define GPIOC_BASE_ADDR XPAR_GPIOC_S00_AXI_BASEADDR
#define GPIOD_BASE_ADDR XPAR_GPIOD_S00_AXI_BASEADDR

// Register Address Define
#define GPIOA ((GPIO_TypeDef *)(GPIOA_BASE_ADDR))
#define GPIOB ((GPIO_TypeDef *)(GPIOB_BASE_ADDR))
#define GPIOC ((GPIO_TypeDef *)(GPIOC_BASE_ADDR))
#define GPIOD ((GPIO_TypeDef *)(GPIOD_BASE_ADDR))

// GPIO State Define
#define GPIO_INPUT  0x00
#define GPIO_OUTPUT 0xff

#define GPIO_PIN_0  0x01
#define GPIO_PIN_1  0x02
#define GPIO_PIN_2  0x04
#define GPIO_PIN_3  0x08
#define GPIO_PIN_4  0x10
#define GPIO_PIN_5  0x20
#define GPIO_PIN_6  0x40
#define GPIO_PIN_7  0x80

#define GPIO_RESET	0
#define GPIO_SET	1


void GPIO_SetMode(GPIO_TypeDef *GPIOx, int mode);
void GPIO_WritePort(GPIO_TypeDef *GPIOx, uint32_t data);
void GPIO_WritePin(GPIO_TypeDef *GPIOx, uint32_t gpio_pin, uint32_t gpio_pin_state);
uint32_t GPIO_GetCR(GPIO_TypeDef *GPIOx);
uint32_t GPIO_GetODR(GPIO_TypeDef *GPIOx);
uint32_t GPIO_ReadPort(GPIO_TypeDef *GPIOx);
uint32_t GPIO_ReadPin(GPIO_TypeDef *GPIOx, uint32_t gpio_pin);



#endif /* SRC_HAL_GPIO_GPIO_H_ */
