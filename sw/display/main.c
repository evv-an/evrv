#define DISPLAY (*(volatile unsigned int *)0x20000004)

int main(void) {
    DISPLAY = 0xC0FFEE;
    return 0;
}