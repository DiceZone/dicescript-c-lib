#ifndef DICESCRIPT_STACK_H
#define DICESCRIPT_STACK_H

#include <stddef.h>
#include <stdint.h>

/* The generated parsers and both evaluators recurse with the input. Input comes
 * from chat messages, so stop while the thread still has stack left: the limits
 * leave half of the smallest default thread stack (512 KiB for secondary threads
 * on Apple platforms, 1 MiB elsewhere). */
#ifndef DS_STACK_BUDGET
#if defined(__APPLE__)
#define DS_STACK_BUDGET ((size_t)256 * 1024)
#else
#define DS_STACK_BUDGET ((size_t)512 * 1024)
#endif
#endif

/* Approximate address of the caller's frame, and whether more than the budget
 * has been used since `base`. */
uintptr_t ds_stack_position(void);
int ds_stack_exhausted(uintptr_t base);

#endif
