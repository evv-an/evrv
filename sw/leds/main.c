#define LEDS (*(volatile unsigned int *)0x20000000)

int main(void) {
    LEDS = 0b1010101010;
    return 0;
}