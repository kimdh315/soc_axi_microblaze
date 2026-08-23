/*
 * LED.h
 *
 *  Created on: 2026. 6. 24.
 *      Author: kccistc
 */


#ifndef SRC_DRIVER_LED_LED_H_
#define SRC_DRIVER_LED_LED_H_

#include "../../hal/GPIO/GPIO.h"
#include <stdint.h>

#define LED_LOW_GPIO  GPIOC
#define LED_HIGH_GPIO GPIOD

void LED_Init();
void LED_WritePort8(GPIO_TypeDef * LedGPIOx, uint8_t led);
void LED_WritePort16(uint16_t led);
void LED_PinOn(uint16_t ledPin);
void LED_PinOff(uint16_t ledPin);
void LED_PinToggle(uint16_t ledPin);

#endif /* SRC_DRIVER_LED_LED_H_ */
