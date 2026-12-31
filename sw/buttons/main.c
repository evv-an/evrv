#define DISPLAY (*(volatile unsigned int *)0x20000004)
#define BUTTONS (*(volatile unsigned int *)0x20000008)

int main(void) {
    while (1) {
        DISPLAY = BUTTONS;
    }
}