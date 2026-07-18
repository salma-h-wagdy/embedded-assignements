#include <pthread.h>
#include <stdio.h>
#include <unistd.h>


pthread_t ptid1 , ptid2, ptid3;


void *threadfunc(void *arg){
    for (int i ; i<20 ; i++)
    { 
        printf("Second no : %d\n", i);
        sleep(1);
        printf("Thread id : %u\n", pthread_self());
        printf("unique meassage : hello there :D \n");

    }
    

    pthread_exit(NULL);
}


int main(){
    printf("PID: %ul\n", getpid());
    pthread_create(&ptid1, NULL, &threadfunc, NULL);
    pthread_create(&ptid2, NULL, &threadfunc, NULL);
    pthread_create(&ptid3, NULL, &threadfunc, NULL);

    

    pthread_join(ptid1, NULL);
    pthread_join(ptid2, NULL);
    pthread_join(ptid3, NULL);

    return 0;


}
