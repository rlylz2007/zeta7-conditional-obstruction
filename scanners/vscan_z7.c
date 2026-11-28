// vscan_z7.c — half-interval zero census for partial harmonic sums, s=5 and s=7.
// For each odd prime p<=PMAX:
//   H_M = sum_{j<=M} j^{-s} mod p
//   k_s(p) = #{1<=M<=(p-3)/2 : H_M == 0 mod p}
//   f_s(p) = [H_{(p-1)/2} == 0 mod p]   (midpoint indicator)
//   kfull_s(p) = #{1<=M<=p-2 : H_M == 0 mod p}  (internal zeros)
// Output: p,k7half,k5half,f7,f5,k7full,k5full
// O(PMAX^2) but only O(p) work per prime; OpenMP parallel over primes.
// Usage: gcc -O3 -fopenmp vscan_z7.c -o vscan_z7 && ./vscan_z7 <PMAX> [threads]
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <omp.h>

static uint8_t *sv; static int *pr; static int npr;
static void sieve(int n){
    sv=calloc(n+1,1);
    for(long long i=2;i<=n;i++) if(!sv[i]) if(i*i<=n) for(long long j=i*i;j<=n;j+=i) sv[j]=1;
    pr=malloc(sizeof(int)*400000); npr=0;
    for(int i=3;i<=n;i+=2) if(!sv[i]) pr[npr++]=i;
}
static inline uint64_t mulmod(uint64_t a,uint64_t b,uint64_t m){ return (uint64_t)(((unsigned __int128)a*b)%m); }
static uint64_t powmod(uint64_t a,uint64_t e,uint64_t m){ uint64_t r=1; while(e){ if(e&1)r=mulmod(r,a,m); a=mulmod(a,a,m); e>>=1;} return r; }

int main(int argc,char**argv){
    int PMAX=argc>1?atoi(argv[1]):2600000;
    if(argc>2) omp_set_num_threads(atoi(argv[2]));
    sieve(PMAX);
    fprintf(stderr,"primes=%d threads=%d\n",npr,omp_get_max_threads());
    FILE *fw=fopen("z7_census.csv","w");
    fprintf(fw,"p,k7half,k5half,f7,f5,k7full,k5full\n");
    clock_t t0=clock();
    #pragma omp parallel
    {
        uint64_t *A=NULL; int cap=0;
        #pragma omp for schedule(dynamic)
        for(int idx=0; idx<npr; idx++){
            uint64_t p=(uint64_t)pr[idx];
            if((int)p>cap){ cap=(int)p+8; A=realloc(A,sizeof(uint64_t)*cap); }
            A[0]=1; for(uint64_t j=1;j<p;j++) A[j]=mulmod(A[j-1],j,p);
            uint64_t cur=powmod(A[p-1],p-2,p);
            for(uint64_t j=p-1;j>=1;j--){ uint64_t iv=mulmod(cur,A[j-1],p); cur=mulmod(cur,j,p); A[j]=iv; }
            long k7h=0,k5h=0,k7f=0,k5f=0; int f7=0,f5=0;
            uint64_t H7=0,H5=0;
            uint64_t half=(p-1)/2;
            for(uint64_t M=1; M<p-1; M++){
                uint64_t x=A[M];
                uint64_t x2=mulmod(x,x,p), x4=mulmod(x2,x2,p);
                uint64_t i7=mulmod(mulmod(x4,x2,p),x,p);
                uint64_t i5=mulmod(x4,x,p);
                H7+=i7; if(H7>=p)H7-=p;
                H5+=i5; if(H5>=p)H5-=p;
                if(H7==0){ if(M<=half){ if(M<= (p-3)/2) k7h++; } else if(M==p-1){} else {} k7f++; }
                if(H5==0){ if(M<= (p-3)/2) k5h++; k5f++; }
                if(M==half){ if(H7==0)f7=1; if(H5==0)f5=1; }
            }
            #pragma omp critical
            fprintf(fw,"%llu,%ld,%ld,%d,%d,%ld,%ld\n",(unsigned long long)p,k7h,k5h,f7,f5,k7f,k5f);
        }
        free(A);
    }
    fclose(fw);
    fprintf(stderr,"DONE %.1fs\n",(double)(clock()-t0)/CLOCKS_PER_SEC);
    return 0;
}
