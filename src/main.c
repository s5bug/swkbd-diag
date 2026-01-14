#include <3ds.h>
#include <malloc.h>
#include <stdio.h>
#include <string.h>

void getPrintInput(void) {
    SwkbdState swkbd = {0};
    swkbd.type = SWKBD_TYPE_NORMAL;
    swkbd.num_buttons_m1 = 0;
    swkbd.max_text_len = 0xFDE8;
    swkbd.button_submits_text[SWKBD_BUTTON_CONFIRM] = true;
    swkbd.initial_text_offset = -1;
    swkbd.dict_offset = -1;
    swkbd.initial_status_offset = -1;
    swkbd.initial_learning_offset = -1;
    swkbd.version = 5;
    swkbd.result = SWKBD_NONE;
    swkbd.status_offset = -1;
    swkbd.learning_offset = -1;
    swkbd.text_offset = -1;

    static Handle shmemHandle;

    size_t shmemSize = 0;
    shmemSize += ((sizeof(u16) * swkbd.max_text_len) + 3) & ~3;
    shmemSize = (shmemSize + 0xFFF) & ~0xFFF;
    swkbd.shared_memory_size = shmemSize;

    void* shmem = memalign(0x1000, swkbd.shared_memory_size);
    if (!shmem) {
        printf("Failed to allocate shared memory\n");
        return;
    }

    Result res = svcCreateMemoryBlock(
        &shmemHandle, (u32) shmem, swkbd.shared_memory_size,
        MEMPERM_READ | MEMPERM_WRITE, MEMPERM_READ | MEMPERM_WRITE
    );
    if (R_FAILED(res)) {
        free(shmem);
        printf("Failed to create shared memory block\n");
        return;
    }

    aptLaunchLibraryApplet(APPID_SOFTWARE_KEYBOARD, &swkbd, sizeof(swkbd), shmemHandle);
    svcCloseHandle(shmemHandle);

    printf("Received:\n");
    u16* text = (u16*) ((size_t) shmem + swkbd.text_offset);
    for (u16 off = 0; off < swkbd.text_length; off += 1) {
        u16 ucsChar = text[off];
        printf("  U+%04x\n", ucsChar);
    }

    free(shmem);
}

int main(void) {
    gfxInitDefault();
    consoleInit(GFX_TOP, nullptr);

    printf("Initialized\n");

    while (aptMainLoop()) {
        hidScanInput();

        u32 kDown = hidKeysDown();

        if (kDown & KEY_START) break;
        if (kDown & KEY_A) getPrintInput();

        gfxFlushBuffers();
        gfxSwapBuffers();

        gspWaitForVBlank();
    }

    gfxExit();
    return 0;
}
