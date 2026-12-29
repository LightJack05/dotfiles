// Switches the radios for the shell's flight mode, through /dev/rfkill.
//
// While it runs, the kernel leaves the flight mode key to us; it would toggle
// every radio by itself. Commands come from stdin, one per line: "block all",
// "unblock bluetooth" and so on. The state goes to stdout after every change, such
// as "wlan=on bluetooth=off". Ends with stdin.
#include <errno.h>
#include <fcntl.h>
#include <linux/rfkill.h>
#include <poll.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>

static const char *const types[] = { "all", "wlan", "bluetooth", "uwb", "wimax", "wwan", "gps", "fm", "nfc" };
enum { TYPES = sizeof types / sizeof *types, DEVICES = 64 };

static struct { int used, type, blocked; } devices[DEVICES];

static void report(void) {
    const char *gap = "";
    for (int type = 1; type < TYPES; type++) {
        int known = 0, on = 0;
        for (int i = 0; i < DEVICES; i++) {
            if (devices[i].used && devices[i].type == type) {
                known = 1;
                on |= !devices[i].blocked;
            }
        }
        if (known) {
            printf("%s%s=%s", gap, types[type], on ? "on" : "off");
            gap = " ";
        }
    }
    printf("\n");
    fflush(stdout);
}

static void command(int fd, char *line) {
    char verb[16], name[16];
    if (sscanf(line, "%15s %15s", verb, name) != 2)
        return;
    int block = !strcmp(verb, "block");
    if (!block && strcmp(verb, "unblock"))
        return;
    for (int type = 0; type < TYPES; type++) {
        if (!strcmp(name, types[type])) {
            struct rfkill_event event = { .type = type, .op = RFKILL_OP_CHANGE_ALL, .soft = block };
            if (write(fd, &event, RFKILL_EVENT_SIZE_V1) < 0)
                perror("Can't switch the radios");
            return;
        }
    }
}

int main(void) {
    int fd = open("/dev/rfkill", O_RDWR | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) {
        perror("Can't open /dev/rfkill");
        return 1;
    }
    if (ioctl(fd, RFKILL_IOCTL_NOINPUT) < 0)
        perror("The kernel keeps handling the flight mode key");

    char input[256];
    size_t length = 0;
    struct pollfd wait[] = { { .fd = fd, .events = POLLIN }, { .fd = STDIN_FILENO, .events = POLLIN } };
    for (;;) {
        if (poll(wait, 2, -1) < 0) {
            if (errno == EINTR)
                continue;
            return 1;
        }
        if (wait[0].revents) {
            struct rfkill_event event;
            ssize_t size;
            while ((size = read(fd, &event, RFKILL_EVENT_SIZE_V1)) >= (ssize_t)RFKILL_EVENT_SIZE_V1) {
                if (event.idx >= DEVICES)
                    continue;
                devices[event.idx].used = event.op != RFKILL_OP_DEL;
                devices[event.idx].type = event.type;
                devices[event.idx].blocked = event.soft || event.hard;
            }
            if (size == 0 || (size < 0 && errno != EAGAIN && errno != EINTR))
                return 1;
            report();
        }
        if (wait[1].revents) {
            ssize_t size = read(STDIN_FILENO, input + length, sizeof input - 1 - length);
            if (size <= 0)
                return 0;
            length += size;
            input[length] = 0;
            char *line = input, *end;
            while ((end = strchr(line, '\n'))) {
                *end = 0;
                command(fd, line);
                line = end + 1;
            }
            length = strlen(line);
            memmove(input, line, length + 1);
            if (length == sizeof input - 1)
                length = 0;
        }
    }
}
