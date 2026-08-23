/*
 * StopWatch.h
 *
 *  Created on: 2026. 6. 24.
 *      Author: kccistc
 */

#ifndef SRC_AP_STOPWATCH_STOPWATCH_H_
#define SRC_AP_STOPWATCH_STOPWATCH_H_

#include "../../driver/LED/LED.h"
#include "../../common/delay/delay.h"
#include "../../driver/FND/FND.h"
#include "../../driver/Button/Button.h"
#include <stdint.h>

#define STOP_STATE_LED 5
#define RUN_STATE_LED  7

#define DOT_POSITION 0x0a

typedef enum {
	STOP = 0,
	RUN,
	CLEAR
} stopWatch_e;

typedef struct {
	uint32_t msec;
	uint32_t sec;
	uint32_t min;
	uint32_t hour;
} stopWatch_t;

void StopWatch_Init();
void StopWatch_Execute();
void StopWatch_ControlState();
void StopWatch_RunTime();
void StopWatch_ClearTime();
void StopWatch_IncTime();
void StopWatch_ControlLed();
void StopWatch_StopLed();
void StopWatch_RunLed();
void StopWatch_ClearLed();
void StopWatch_DispWatch();

void PutDigit2(char *buf, uint32_t val);


#endif /* SRC_AP_STOPWATCH_STOPWATCH_H_ */
