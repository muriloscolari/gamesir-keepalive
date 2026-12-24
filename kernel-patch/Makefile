obj-m += xpad.o

KVERSION ?= $(shell uname -r)
KDIR ?= /lib/modules/$(KVERSION)/build

ifneq ($(wildcard $(KDIR)/.config),)
ifeq ($(shell grep -q '^CONFIG_CC_IS_CLANG=y$$' $(KDIR)/.config && echo y),y)
KBUILD_LLVM := LLVM=1
endif
endif

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) $(KBUILD_LLVM) modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) $(KBUILD_LLVM) clean
