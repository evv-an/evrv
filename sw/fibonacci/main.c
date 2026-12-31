#define DISPLAY (*(volatile unsigned int *)0x20000004)

int main(void) {
    unsigned int a = 0;
    unsigned int b = 1;

    while (1) {
        DISPLAY = a;
        volatile unsigned int i = 0;
        while (i < 3500000) { 
            i = i + 1;
        }
        unsigned int next = (a + b);
        a = b;
        b = next;
    }
}