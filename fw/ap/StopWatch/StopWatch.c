#include "Stopwatch.h"

stopWatch_e stopWatchState;
uint32_t stopWatchLed;
uint32_t stopWatchStateLed;
uint32_t timeData;
stopWatch_t stopWatchTimeData;

uint8_t uart_rx_data;
//uint8_t spi_rx_data;

void StopWatch_Init() {

   LED_Init();
   FND_Init();
   Button_Init();

   stopWatchState = STOP;
   timeData = 0;
   stopWatchLed = 0x01;
   stopWatchStateLed = 0;
   uart_rx_data = 0;
   //spi_rx_data = 0;

   stopWatchTimeData.hour = 0;
   stopWatchTimeData.min = 0;
   stopWatchTimeData.sec = 0;
   stopWatchTimeData.msec = 0;
}

void StopWatch_Execute() {

   StopWatch_RunTime();
   StopWatch_ControlState();
   StopWatch_DispWatch();
}

void StopWatch_DispWatch() {
   // if (stopWatchTimeData.msec % 10 < 5) { // 1의 자리가 5보다 작으면
   //    FND_SetDP(FND_DIGIT_1, FND_DP_ON);
   // } else {
   //    FND_SetDP(FND_DIGIT_1, FND_DP_OFF);
   // }
   
   // if (stopWatchTimeData.msec < 50) { // 1의 자리가 50보다 작으면
   //    FND_SetDP(FND_DIGIT_3, FND_DP_ON);
   // } else {
   //    FND_SetDP(FND_DIGIT_3, FND_DP_OFF);
   // }

   timeData = (stopWatchTimeData.min % 10 * 1000) + (stopWatchTimeData.sec * 10)
               + (stopWatchTimeData.msec / 10 % 10);
   
   //FND_SetNum(timeData);
   StopWatch_ControlLed();
}

void StopWatch_ControlState() {

   switch (stopWatchState) {
   case STOP:
      if (Button_GetState(&hbtnRunStop) == ACT_PUSHED) {
         stopWatchState = RUN;
      } else if (Button_GetState(&hbtnClear) == ACT_PUSHED) {
         stopWatchState = CLEAR;
      } else if (uart_rx_data == 'r') {
         uart_rx_data = 0;
         stopWatchState = RUN;
      } else if (uart_rx_data == 'c') {
         uart_rx_data = 0;
         stopWatchState = CLEAR;
      }
      break;
   case RUN:
      if (Button_GetState(&hbtnRunStop) == ACT_PUSHED) {
         stopWatchState = STOP;
      } else if (uart_rx_data == 'r') {
         uart_rx_data = 0;
         stopWatchState = STOP;
      }
      break;
   case CLEAR:
      stopWatchState = STOP;
      StopWatch_ClearTime();
      break;
   default:
      stopWatchState = STOP;
      break;
   }
}

void StopWatch_ClearTime() {

   stopWatchTimeData.msec = 0;
   stopWatchTimeData.sec = 0;
   stopWatchTimeData.min = 0;
   stopWatchTimeData.hour = 0;

}

void StopWatch_IncTime() {

   if (stopWatchTimeData.msec == 99) {
      stopWatchTimeData.msec = 0;
   } else {
      stopWatchTimeData.msec++;
      return;
   }

   if (stopWatchTimeData.sec == 59) {
      stopWatchTimeData.sec = 0;
   } else {
      stopWatchTimeData.sec++;
      return;
   }

   if (stopWatchTimeData.min == 59) {
      stopWatchTimeData.min = 0;
   } else {
      stopWatchTimeData.min++;
      return;
   }

   if (stopWatchTimeData.hour == 23) {
      stopWatchTimeData.hour = 0;
   } else {
      stopWatchTimeData.hour++;
      return;
   }
}

void StopWatch_RunTime() {

   static uint32_t prevTime = 0;
   uint32_t curTime = millis();

   if (curTime - prevTime < 10) // 10ms = 0.01s
      return;
   prevTime = curTime;

   if (stopWatchState == RUN) {
      StopWatch_IncTime();
   }
}

void StopWatch_ControlLed() {

   switch (stopWatchState) {
   case STOP:
      StopWatch_StopLed();
      break;
   case RUN:
      StopWatch_RunLed();
      break;
   case CLEAR:
      StopWatch_ClearLed();
      break;
   default:
      stopWatchState = STOP;
      break;
   }
}

void StopWatch_StopLed() {

   stopWatchStateLed |= (1 << STOP_STATE_LED);
   stopWatchStateLed &= ~(1 << RUN_STATE_LED);
   LED_WritePort8(LED_HIGH_GPIO, stopWatchStateLed);
}

void StopWatch_RunLed() {

   static uint32_t prevTime = 0;
   uint32_t curTime = millis(); // 1ms

   stopWatchStateLed &= ~(1 << STOP_STATE_LED);
   stopWatchStateLed |= (1 << RUN_STATE_LED);
   LED_WritePort8(LED_HIGH_GPIO, stopWatchStateLed);

   if (curTime - prevTime < 100) // 100ms = 0.1s
      return;
   prevTime = curTime;

   stopWatchLed = (stopWatchLed << 1) | (stopWatchLed >> 7);
   LED_WritePort8(LED_LOW_GPIO, stopWatchLed);

}

void StopWatch_ClearLed() {

   stopWatchLed = 0x01;
   LED_WritePort8(LED_LOW_GPIO, stopWatchLed);
}


void PutDigit2(char *buf, uint32_t val)
{
    buf[0] = '0' + (val / 10) % 10;
    buf[1] = '0' + val % 10;
}