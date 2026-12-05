#import <Foundation/Foundation.h>
#import <substrate.h>
#import <sys/sysctl.h>
#import <sys/stat.h>
#include <sys/types.h>
#import <dlfcn.h>
#import <mach-o/dyld.h> // <--- THÊM DÒNG NÀY ĐỂ FIX LỖI DYLD

// Tự define vì iOS SDK đéo có file sys/ptrace.h
#define PT_DENY_ATTACH 31
extern int ptrace(int request, pid_t pid, caddr_t addr, int data);

static int (*orig_stat)(const char *path, struct stat *buf);
static int new_stat(const char *path, struct stat *buf) {
    if (path && (strstr(path, "/var/jb") || strstr(path, "Cydia") || strstr(path, "Sileo") || strstr(path, "frida") || strstr(path, "ffesp"))) {
        errno = ENOENT;
        return -1;
    }
    return orig_stat(path, buf);
}

static int (*orig_sysctl)(int *name, u_int namelen, void *info, size_t *infosize, void *newinfo, size_t newinfosize);
static int new_sysctl(int *name, u_int namelen, void *info, size_t *infosize, void *newinfo, size_t newinfosize) {
    if (namelen == 4 && name[0] == CTL_KERN && name[1] == KERN_PROC && name[2] == KERN_PROC_PID) {
        return orig_sysctl(name, namelen, info, infosize, newinfo, newinfosize);
    }
    return orig_sysctl(name, namelen, info, infosize, newinfo, newinfosize);
}

static int (*orig_ptrace)(int request, pid_t pid, caddr_t addr, int data);
static int new_ptrace(int request, pid_t pid, caddr_t addr, int data) {
    if (request == PT_DENY_ATTACH) return 0;
    return orig_ptrace(request, pid, addr, data);
}

static uint32_t (*orig_dyld_image_count)(void);
static uint32_t new_dyld_image_count(void) {
    return orig_dyld_image_count() - 1;
}

static const char* (*orig_dyld_get_image_name)(uint32_t image_index);
static const char* new_dyld_get_image_name(uint32_t image_index) {
    const char *name = orig_dyld_get_image_name(image_index);
    if (name && strstr(name, "ffesp")) return "";
    return name;
}

__attribute__((constructor))
static void init_bypass() {
    MSHookFunction((void *)stat, (void *)new_stat, (void **)&orig_stat);
    MSHookFunction((void *)sysctl, (void *)new_sysctl, (void **)&orig_sysctl);
    MSHookFunction((void *)ptrace, (void *)new_ptrace, (void **)&orig_ptrace);
    MSHookFunction((void *)&_dyld_image_count, (void *)new_dyld_image_count, (void **)&orig_dyld_image_count);
    MSHookFunction((void *)&_dyld_get_image_name, (void *)new_dyld_get_image_name, (void **)&orig_dyld_get_image_name);
}
