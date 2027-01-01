/* cage offers xdg_wm_base version 5; a nested Hyprland refuses less than 6, which wlroots can do. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>

void *wlr_xdg_shell_create(void *display, uint32_t version) {
    void *(*real)(void *, uint32_t) = (void *(*)(void *, uint32_t))dlsym(RTLD_NEXT, "wlr_xdg_shell_create");
    return real(display, version < 6 ? 6 : version);
}
