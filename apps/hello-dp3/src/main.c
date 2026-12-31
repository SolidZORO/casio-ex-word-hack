typedef struct {
    unsigned short w1;
    unsigned char idx;
    unsigned char size;
    unsigned short style;
} font_t;

extern void sys_0x07(void);
extern void sys_0x01(int origin, int x, int width, int height);
extern void sys_printxy(int x, int y, const char *text, const font_t *font);

#ifndef HELLO_WAIT_ITERATIONS
#define HELLO_WAIT_ITERATIONS 60000000UL
#endif

#define SCREEN_WIDTH 0x210
#define SCREEN_HEIGHT 0x140

static int has_casiodics_header(void)
{
    const volatile unsigned char *header =
        (const volatile unsigned char *)0x8000ff80;
    const char signature[] = "CASIODICS";
    int index;

    for (index = 0; index < 9; index++) {
        if (header[index] != (unsigned char)signature[index])
            return 0;
    }
    return 1;
}

static void wait_briefly(void)
{
    volatile unsigned long remaining = HELLO_WAIT_ITERATIONS;

    while (remaining-- > 0) {
    }
}

int main(void *argument)
{
    int origin;
    font_t title_font;
    font_t body_font;

    if (*(const long *)argument == 1)
        return -1;

    origin = has_casiodics_header() ? 0 : -48;

    title_font.w1 = 0;
    title_font.idx = 1;
    title_font.size = 0x10;
    title_font.style = 0x01;

    body_font.w1 = 0;
    body_font.idx = 1;
    body_font.size = 0x10;
    body_font.style = 0x00;

    sys_0x07();
    sys_printxy(24 + origin, 24, "Hello, world!", &title_font);
    sys_printxy(24 + origin, 56, "Native DP3 / SH3 add-on", &body_font);
    sys_printxy(24 + origin, 80, "Returning to menu...", &body_font);
    sys_0x01(origin, 0, SCREEN_WIDTH, SCREEN_HEIGHT);

    wait_briefly();
    return -2;
}
