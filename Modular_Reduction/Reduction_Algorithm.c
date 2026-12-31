#include <stdio.h>

void Shift_and_Subtract(int R, int D) {
    int r = R < 0 ? 0u - R : R;
    int d = D;

    while (d <= (r >> 1)) {
        d <<= 1;
    }

    while (d >= D) {
        if (r >= d) {
            r -= d;
        }
        d >>= 1;
    }

    if (R < 0 && r != 0) {
        r = D - r;
    }
    printf("%d mod %d = %u\n", R, D, r);
}

void Classical_Reduction(int R, int D) {
    Shift_and_Subtract(R, D);
}

int main()
{
    int R = 70, D = 11;

    Classical_Reduction(R, D);

    return 0;
}
