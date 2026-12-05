#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include "ff_game.h"
#include <unistd.h>

extern "C" void ff_worker_start(void);
extern "C" void ff_ui_install(void);
extern "C" void ff_boot(void);

static void ff_start_sequence(void) {
    // Đợi 10s cho game load xong sảnh chờ, tránh crash do gọi il2cpp sớm
    sleep(10);
    
    BOOL ok = NO;
    for (int i = 0; i < 30; i++) {
        ff_boot();
        if (ff::resolved()) { ok = YES; break; }
        sleep(1);
    }
    if (!ok) {
        NSLog(@"[FF] Khong resolve duoc class (ten ham bi doi? dung menu Dump de xem)");
        return;
    }
    NSLog(@"[FF] Resolve OK, bat worker");
    ff_worker_start();

    dispatch_async(dispatch_get_main_queue(), ^{
        ff_ui_install();
    });
}

__attribute__((constructor))
static void tweak_init() {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        ff_start_sequence();
    });
}
