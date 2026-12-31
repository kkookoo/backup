// #include <stdio.h>

// long long mod_pow(long long a, long long b, long long mod) {            // a^b mod mod
//     long long result = 1;
//     long long base = a % mod;

//     while (b > 0) {
//         if (b % 2 == 1) {
//             result = result * base % mod;
//         }

//         base = base * base % mod;
//         b /= 2;
//     }

//     return result;
// }


// long long mod_inv(long long a, long long mod) {                         // a^(-1) mod mod
//     return mod_pow(a, mod - 2, mod);
// }


// void naive_ntt(long long a[], long long result[], int n, long long w, long long mod) {                  // naive NTT implementation
//     for (int k = 0; k < n; k++) {
//         long long total = 0;

//         for (int j = 0; j < n; j++) {
//             long long power = mod_pow(w, (long long)j * k, mod);
//             total += a[j] * power;
//             total %= mod;
//         }

//         result[k] = total;
//     }
// }


// void naive_intt(long long y[], long long result[], int n, long long w, long long mod) {                 // naive inverse NTT implementation
//     long long w_inv = mod_inv(w, mod);
//     long long n_inv = mod_inv(n, mod);

//     for (int j = 0; j < n; j++) {
//         long long total = 0;

//         for (int k = 0; k < n; k++) {
//             long long power = mod_pow(w_inv, (long long)j * k, mod);
//             total += y[k] * power;
//             total %= mod;
//         }

//         result[j] = total * n_inv % mod;
//     }
// }


// void multiply_ntt(long long A[], long long B[], long long C[], int n, long long w, long long mod) {     // multiply two polynomials using NTT
//     long long A_ntt[8];
//     long long B_ntt[8];
//     long long C_ntt[8];

//     naive_ntt(A, A_ntt, n, w, mod);
//     naive_ntt(B, B_ntt, n, w, mod);

//     for (int i = 0; i < n; i++) {
//         C_ntt[i] = A_ntt[i] * B_ntt[i] % mod;
//     }

//     naive_intt(C_ntt, C, n, w, mod);
// }


// int main(void) {
//     long long mod = 17;
//     int n = 8;
//     long long w = 9;

//     long long A[8] = {1, 2, 0, 0, 0, 0, 0, 0};
//     long long B[8] = {3, 4, 0, 0, 0, 0, 0, 0};
//     long long C[8];

//     multiply_ntt(A, B, C, n, w, mod);

//     printf("C = ");
//     for (int i = 0; i < n; i++) {
//         printf("%lld ", C[i]);
//     }
//     printf("\n");

//     return 0;
// }

#include <stdio.h>

long long mod_pow(long long a, long long b, long long mod) {
    long long result = 1;
    long long base = a % mod;

    while (b > 0) {
        if (b % 2 == 1) {
            result = result * base % mod;
        }

        base = base * base % mod;
        b /= 2;
    }

    return result;
}


long long mod_inv(long long a, long long mod) {
    return mod_pow(a, mod - 2, mod);
}


void fast_ntt(long long a[], long long result[], int n, long long w, long long mod) {
    if (n == 1) {
        result[0] = a[0] % mod;
        return;
    }

    int half = n / 2;

    long long even[half];
    long long odd[half];

    for (int i = 0; i < half; i++) {
        even[i] = a[2 * i];
        odd[i] = a[2 * i + 1];
    }

    long long even_ntt[half];
    long long odd_ntt[half];

    long long w_squared = w * w % mod;

    fast_ntt(even, even_ntt, half, w_squared, mod);
    fast_ntt(odd, odd_ntt, half, w_squared, mod);

    long long root = 1;

    for (int k = 0; k < half; k++) {
        long long u = even_ntt[k];
        long long v = root * odd_ntt[k] % mod;

        result[k] = (u + v) % mod;
        result[k + half] = (u - v + mod) % mod;

        root = root * w % mod;
    }
}


void fast_intt(long long y[], long long result[], int n, long long w, long long mod) {
    long long w_inv = mod_inv(w, mod);
    long long n_inv = mod_inv(n, mod);

    fast_ntt(y, result, n, w_inv, mod);

    for (int i = 0; i < n; i++) {
        result[i] = result[i] * n_inv % mod;
    }
}


void multiply_ntt(long long A[], long long B[], long long C[], int n, long long w, long long mod) {
    long long A_ntt[n];
    long long B_ntt[n];
    long long C_ntt[n];

    fast_ntt(A, A_ntt, n, w, mod);
    fast_ntt(B, B_ntt, n, w, mod);

    for (int i = 0; i < n; i++) {
        C_ntt[i] = A_ntt[i] * B_ntt[i] % mod;
    }

    fast_intt(C_ntt, C, n, w, mod);
}


int main(void) {
    long long mod = 17;
    int n = 8;
    long long w = 9;

    long long A[8] = {1, 2, 0, 0, 0, 0, 0, 0};
    long long B[8] = {3, 4, 0, 0, 0, 0, 0, 0};
    long long C[8];

    multiply_ntt(A, B, C, n, w, mod);

    printf("C = ");
    for (int i = 0; i < n; i++) {
        printf("%lld ", C[i]);
    }
    printf("\n");

    return 0;
}