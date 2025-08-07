#include "app_main.h"
#include "wk_gpio.h"
void app_main(void)
{
    while (1)
    {
        gpio_bits_toggle(LED_GPIO_PORT, LED_PIN);
        wk_delay_ms(500);
    }
}       