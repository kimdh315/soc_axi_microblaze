#include "FND.h"

uint32_t fndNumber = 0;
uint32_t fndDPData = 0;

void FND_Init() {

   uint32_t fndComTemp = GPIO_GetCR(GPIOB); // GPIOB를 read한 것
   fndComTemp |= 0x0f; // 하위 4bit만 출력모드로 설정
   GPIO_SetMode(FND_COM_GPIO, fndComTemp);
   GPIO_SetMode(FND_DATA_GPIO, 0xff); // 8bit 출력모드로 설정

}

void FND_SetNum(uint32_t num) {

   fndNumber = num;
}

void FND_Execute() {

   FND_DispNum(fndNumber);
}

void FND_SelDigit(uint32_t digit) {

   uint32_t digitPos;

   digitPos = GPIO_GetODR(FND_COM_GPIO);
   digitPos = (digitPos | 0x0f) & ~(1 << digit); // select (하위 4bit만 변화시키겠다)

   GPIO_WritePort(FND_COM_GPIO, digitPos);

}

void FND_SetDP(uint32_t fndDigitSel, uint32_t fndDpState) {

   if (fndDpState == FND_DP_ON) {
      fndDPData |= 1 << fndDigitSel;
   } else {
      fndDPData &= ~ (1 << fndDigitSel);
   }
}

void FND_DispDigit(uint32_t num, uint8_t fndDP) {

   uint32_t fndData;

   uint8_t fndFont[16] = {0xc0, 0xf9, 0xa4, 0xb0, 0x99, 0x92, 0x82, 0xf8,
         0x80, 0x90, 0x88, 0x83, 0xc6, 0xa1, 0x86, 0x8e};

   if (fndDP) {
         fndData = fndFont[num] & ~(0x80); // DP ON
      } else {
         fndData = fndFont[num] | 0x80; // DP OFF
      }

   GPIO_WritePort(FND_DATA_GPIO, fndData);
}

void FND_DispAllOff() {

   uint32_t digitPos;

   digitPos = GPIO_GetODR(FND_COM_GPIO);
   digitPos = digitPos | 0x0f; // 하위 4bit 1로 출력

   GPIO_WritePort(FND_COM_GPIO, digitPos);
}

void FND_DispNum(uint32_t num) {

   static uint32_t fndDigitState = 0;
   fndDigitState = (fndDigitState + 1) % 4;

   FND_DispAllOff();

   switch (fndDigitState) {
   case 0:
   FND_DispDigit(num%10, fndDPData & 0x01); // 1의 자리
   FND_SelDigit(FND_DIGIT_0);
   break;

   case 1:
   FND_DispDigit(num/10%10, fndDPData & 0x02); // 10의 자리
   FND_SelDigit(FND_DIGIT_1);
   break;

   case 2:
   FND_DispDigit(num/100%10, fndDPData & 0x04); // 100의 자리
   FND_SelDigit(FND_DIGIT_2);
   break;

   case 3:
   FND_DispDigit(num/1000%10, fndDPData & 0x08); // 1000의 자리
   FND_SelDigit(FND_DIGIT_3);
   break;

   }
}

