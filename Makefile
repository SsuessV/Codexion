CC = cc
CFLAGS = -Wall -Wextra -Werror -pthread

SRCS = main.c initialization.c simulation.c
OBJS = $(SRCS:.c=.o)

all: $(NAME)