#define CONSOLE (*(volatile unsigned char *)0x10000000)

int main(void) {
    CONSOLE = 'H';
    CONSOLE = 'i';
    CONSOLE = '\n';
    return 0;
}