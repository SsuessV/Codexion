*This project has been created as part of the 42 curriculum by suyoun.*

# Codexion

## Description

The **codexion** project is a concurrency programming exercise that focuses on thread management and resource synchronization in C using POSIX threads (pthreads).

The **objective** of this project is to simulate multiple coders working simultaneously in a shared environment, where each coder requires two USB dongles to compile their code.

Each coder is represented by an independent thread. Coders alternate between three activities:

* **Compiling:** Requires holding two dongles simultaneously.
* **Debugging:** Takes place after compiling, without holding any dongles.
* **Refactoring:** Takes place after debugging, without holding any dongles.

After refactoring, the coder attempts to acquire two dongles again and starts another compilation cycle.

The simulation ends when either a coder burns out by failing to start compiling before their deadline, or all coders have completed the required number of compilations.

The project introduces important concepts such as:

* Multithreading and POSIX threads
* Mutexes and condition variables
* Race conditions and resource synchronization
* Deadlock and starvation prevention
* FIFO and EDF scheduling algorithms
* Priority queues and binary heaps
* Time management and precise burnout detection
* Memory management and thread-safe logging

The main challenge is to ensure that all coders can access shared resources safely and fairly while avoiding deadlocks, starvation, and race conditions.

---

## Instructions

### Compilation

To compile the project, run:

```bash
make
```

The Makefile compiles the program using:

```bash
-Wall -Wextra -Werror -pthread
```

To remove object files:

```bash
make clean
```

To remove object files and the executable:

```bash
make fclean
```

To recompile the project:

```bash
make re
```

### Usage

Run the program using the following format:

```bash
./codexion number_of_coders time_to_burnout time_to_compile time_to_debug time_to_refactor number_of_compiles_required dongle_cooldown scheduler
```

The program requires exactly eight arguments.

Example:

```bash
./codexion 5 800 200 200 200 5 50 fifo
```

### Arguments

| Argument | Description |
|---|---|
| `number_of_coders` | Number of coders and USB dongles |
| `time_to_burnout` | Maximum time in milliseconds before a coder burns out |
| `time_to_compile` | Time required to compile |
| `time_to_debug` | Time spent debugging |
| `time_to_refactor` | Time spent refactoring |
| `number_of_compiles_required` | Number of successful compilations required per coder |
| `dongle_cooldown` | Time in milliseconds a dongle remains unavailable after being released |
| `scheduler` | Resource scheduling algorithm: `fifo` or `edf` |

### Scheduling Algorithms

The program supports two scheduling policies:

**FIFO (First In, First Out)**

Dongles are granted to coders according to the order in which their requests arrive. The earliest request receives priority.

**EDF (Earliest Deadline First)**

Dongles are granted according to the earliest burnout deadline.

The deadline is calculated using:

```c
last_compile_start + time_to_burnout
```

When deadlines are equal, a deterministic tie-breaking rule is used to ensure consistent scheduling.

### Output

The program displays state changes using timestamps in milliseconds.

Example:

```text
0 1 has taken a dongle
1 1 has taken a dongle
1 1 is compiling
201 1 is debugging
401 1 is refactoring
402 2 has taken a dongle
403 2 has taken a dongle
403 2 is compiling
603 2 is debugging
803 2 is refactoring
```

A burnout message is displayed when a coder exceeds their deadline.

---

## Algorithm Explanation and Justification

The project uses multithreading to simulate multiple coders working concurrently.

Each coder has an independent thread responsible for managing their compilation, debugging, and refactoring cycles.

Since all coders share the same dongles, synchronization mechanisms are required to coordinate access and prevent multiple threads from acquiring the same resource.

### Core Idea

Each coder follows this general sequence:

1. Request the two required dongles.
2. Wait until both dongles are available and granted according to the selected scheduling policy.
3. Acquire both dongles.
4. Start compiling and update their last compilation start time.
5. Release both dongles after compilation.
6. Debug for the specified duration.
7. Refactor for the specified duration.
8. Repeat the process until the simulation ends or the required number of compilations is reached.

A separate monitor thread continuously checks the state of all coders to detect burnout and determine when the simulation should stop.

### Scheduling and Resource Management

A priority queue implemented using a binary heap is used to manage dongle requests.

The scheduling policy determines which coder receives priority when multiple coders request the same dongle.

* FIFO prioritizes requests according to arrival order.
* EDF prioritizes requests according to their burnout deadlines.

Dongle cooldown is also taken into account. After a dongle is released, it cannot be acquired again until its cooldown period has elapsed.

This ensures that resource allocation follows the rules defined by the assignment.

---

## Blocking Cases Handled

The implementation addresses several concurrency problems that may occur when multiple threads compete for shared resources.

### 1. Deadlock Prevention

A deadlock can occur when multiple coders hold one dongle each while waiting indefinitely for another dongle.

The implementation must prevent circular waiting and ensure that coders do not remain blocked indefinitely.

The four Coffman conditions are considered:

* Mutual exclusion
* Hold and wait
* No preemption
* Circular wait

The resource acquisition strategy is designed to prevent deadlock by breaking at least one of these conditions.

### 2. Starvation Prevention

Starvation occurs when a coder repeatedly loses access to the dongles because other coders continuously receive priority.

The scheduling mechanism ensures fair resource allocation.

Under EDF scheduling, the implementation must guarantee that no coder is starved, provided the parameters are feasible.

### 3. Dongle Cooldown

After a coder releases a dongle, the dongle remains unavailable for the configured cooldown period.

The availability of each dongle is tracked and synchronized to prevent premature acquisition.

### 4. Precise Burnout Detection

A separate monitor thread checks whether any coder has exceeded their burnout deadline.

The burnout deadline is calculated from the last compilation start time and the configured burnout duration.

The monitor must detect burnout accurately and display the corresponding message within 10 milliseconds of the actual burnout time.

### 5. Race Condition Prevention

Shared data, including dongle states, coder states, and simulation status, must be protected against concurrent access.

Mutexes are used to ensure that critical operations cannot be modified simultaneously by multiple threads.

### 6. Log Serialization

Multiple coder threads may attempt to print messages simultaneously.

A dedicated logging mutex ensures that messages are printed without interleaving, preserving the required output format.

---

## Thread Synchronization Mechanisms

The project uses POSIX threading primitives to coordinate access to shared resources and ensure safe communication between coder threads and the monitor thread.

### 1. pthread_mutex_t

Mutexes are used to protect shared resources and critical sections.

They prevent multiple threads from modifying the same shared data simultaneously.

Examples include:

* Protecting individual dongle states.
* Protecting the simulation termination state.
* Protecting coder information shared with the monitor.
* Serializing output messages.

A thread must acquire the corresponding mutex before accessing protected data and release it after completing the operation.

### 2. pthread_cond_t

Condition variables allow threads to wait for specific conditions without continuously checking resource availability.

They can be used to coordinate waiting coders and notify them when dongles become available.

The implementation uses condition variables together with mutexes to ensure that shared state is checked safely.

Relevant operations include:

* `pthread_cond_wait()` for waiting until a condition changes.
* `pthread_cond_timedwait()` for waiting with a timeout.
* `pthread_cond_signal()` for notifying a waiting thread.
* `pthread_cond_broadcast()` for notifying multiple waiting threads.

### 3. Monitor Thread Synchronization

The monitor thread observes coder states and checks their burnout deadlines.

Mutexes protect shared information so that coder threads and the monitor cannot access or modify critical data unsafely.

When the simulation ends, the termination state is updated and waiting threads are notified so that they can stop safely.

### 4. Thread-Safe Communication

Synchronization mechanisms ensure that coder threads and the monitor thread can safely share information.

For example, when a coder starts compiling, their last compilation start time must be updated consistently so that the monitor can calculate the correct burnout deadline.

Similarly, when a coder burns out or all coders complete their required compilations, the simulation termination state must be communicated safely to every thread.

---

## Resources

* [Multithreading in C] https://www.geeksforgeeks.org/c/multithreading-in-c/
* [Threads in Computer Processor/CPU] https://www.geeksforgeeks.org/operating-systems/what-are-threads-in-computer-processor-or-cpu/
* To remind myself of the C basics after Python modules
[Header Files in C] https://www.geeksforgeeks.org/c/header-files-in-c-cpp-and-its-uses/
[Makefile in C] https://makefiletutorial.com/
https://www.youtube.com/watch?v=yWLkyN_Satk
* [POSIX Threads Programming](https://hpc-tutorials.llnl.gov/posix/)
* [Linux man pages - pthreads](https://man7.org/linux/man-pages/man7/pthreads.7.html)
* [pthread_mutex_lock documentation](https://man7.org/linux/man-pages/man3/pthread_mutex_lock.3p.html)
* [pthread_cond_wait documentation](https://man7.org/linux/man-pages/man3/pthread_cond_wait.3p.html)
* [gettimeofday documentation](https://man7.org/linux/man-pages/man2/gettimeofday.2.html)
* [clock_gettime documentation](https://man7.org/linux/man-pages/man3/clock_gettime.3.html)
* Discussions and code reviews with 42 peers.

### AI Usage

AI tools (such as ChatGPT) were used during this project for:

* Understanding concurrency and multithreading concepts.
* Clarifying the differences between processes and threads.
* Understanding POSIX thread functions, mutexes, and condition variables.
* Exploring deadlocks, race conditions, and starvation.
* Understanding FIFO and EDF scheduling algorithms.
* Learning about priority queues and binary heaps.
* Reviewing algorithm design and discussing possible synchronization strategies.
* Debugging assistance and explaining C code.
* Preparing documentation and improving the README structure.

AI was used as a learning and reference tool. Generated explanations and suggestions were reviewed and tested to ensure understanding.

All implementation decisions and code must be understood, tested, and validated by the project author.

---

## Additional Notes

Codexion provides practical experience with concurrent programming and resource synchronization in C.

It demonstrates how multiple threads can safely share limited resources while respecting scheduling policies and time constraints.

The project builds a foundation for understanding more advanced topics in operating systems, parallel programming, and synchronization.