#import <Foundation/Foundation.h>
#import <substrate.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>

#define PT_DENY_ATTACH 31
extern int ptrace(int request, pid_t pid, caddr_t addr, int data);

static int (*orig_ptrace)(int request, pid_t pid, caddr_t addr, int data);
static int new_ptrace(int request, pid_t pid, caddr_t addr, int data) {
    if (request == PT_DENY_ATTACH) return 0;
    return orig_ptrace(request, pid, addr, data);
}

static const char* (*orig_dyld_get_image_name)(uint32_t image_index);
static const char* new_dyld_get_image_name(uint32_t image_index) {
    const char *name = orig_dyld_get_image_name(image_index);
    if (name && strstr(name, "ffesp")) return "";
    return name;
}

__attribute__((constructor))
static void init_bypass() {
    MSHookFunction((void *)ptrace, (void *)new_ptrace, (void **)&orig_ptrace);
    MSHookFunction((void *)&_dyld_get_image_name, (void *)new_dyld_get_image_name, (void **)&orig_dyld_get_image_name);
}
