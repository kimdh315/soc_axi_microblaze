/*
 * TMR.h
 *
 *  Created on: 2026. 6. 26.
 *      Author: kccistc
 */

#ifndef SRC_HAL_TMR_TMR_H_
#define SRC_HAL_TMR_TMR_H_

#include "xparameters.h"
#include <stdint.h>

typedef struct{
	uint32_t CR;
	uint32_t PSC;
	uint32_t ARR;
	uint32_t CNT;
} TMR_TypeDef;

#define TMR0_BASEADDR XPAR_TIMER_0_S00_AXI_BASEADDR
#define TMR0 (TMR_TypeDef *)TMR0_BASEADDR

#define TMR_EN_BIT 0
#define TMR_IE_BIT 1

void TMR_SetPSC(TMR_TypeDef *tmr, uint32_t psc);
uint32_t TMR_GetPSC(TMR_TypeDef *tmr);
void TMR_SetARR(TMR_TypeDef *tmr, uint32_t arr);
uint32_t TMR_GetARR(TMR_TypeDef *tmr);
void TMR_SetCNT(TMR_TypeDef *tmr, uint32_t cnt);
uint32_t TMR_GetCNT(TMR_TypeDef *tmr);
void TMR_StartTimer(TMR_TypeDef *tmr);
void TMR_StopTimer(TMR_TypeDef *tmr);
void TMR_StartInterrupt(TMR_TypeDef *tmr);
void TMR_StopInterrupt(TMR_TypeDef *tmr);



#endif /* SRC_HAL_TMR_TMR_H_ */
