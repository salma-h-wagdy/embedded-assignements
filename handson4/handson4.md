# Assignment 4 : Static and Shared Library Compilation & Analysis

## Objective

Given three .c files (`main.c`, `error_functions.c`, `get_num.c`), 
build static and shared libraries (`.a` & `.so`) 
Link them into two separate applications ( (main.c +.so), (main.c +.a) which I called `app_static` and `app_dynamic`) and 
use binary utilities (`size`, `readelf`, `nm`) to observe differences, 
and finally make a makefile to compile and clean the files. 


## Compilation and Execution
I created a make file to automate the task as listed in the requirements, which sequentially executed the following steps:

1. **Static Library generation:**

   ```bash
   gcc -Wall -g -c error_functions.c -o error_functions.o
   gcc -Wall -g -c get_num.c -o get_num.o
   ar rcs libtlpi.a error_functions.o get_num.o
   gcc -Wall -g main.c -L. -ltlpi -o app_static

2. **Shared Library Generation:**

    ```bash
    gcc -Wall -g -fPIC -c error_functions.c -o error_functions.pic.o
    gcc -Wall -g -fPIC -c get_num.c -o get_num.pic.o
    gcc -shared -o libtlpi.so error_functions.pic.o get_num.pic.o
    gcc -Wall -g main.c -L. -ltlpi -Wl,-rpath,. -o app_dynamic

    ```

3. **Analysis & Findings:**

- **Size Comparison** (`size`)

    ```bash
    text    data     bss     dec     hex filename
    8942    1760      48   10750    29fe app_static
    1436     624       8    2068     814 app_dynamic
    ```

    - `app_static` is larger than `app_dynamic` (in machine code)

    - as explianed in the lab:  static link bundles the code of referenced library functions directly into `app_static`, while `app_dynamic` remains small because it relies on the library code inside external `.so` variables loaded at runtime

- **Shared Library Symbol** (`readelf -s`)

    ```bash
        21: 000000000000245e   188 FUNC    GLOBAL DEFAULT   12 errExit
        25: 0000000000002b91   108 FUNC    GLOBAL DEFAULT   12 getInt
        27: 00000000000025d6   186 FUNC    GLOBAL DEFAULT   12 errExitEN
        33: 000000000000245e   188 FUNC    GLOBAL DEFAULT   12 errExit
        41: 00000000000025d6   186 FUNC    GLOBAL DEFAULT   12 errExitEN
        46: 0000000000002b91   108 FUNC    GLOBAL DEFAULT   12 getInt
    ```

    - output proves that functions like `errExit` and `getInt` are embedded in `libtlpi.so`, and are marked as GLOBAL symbols with type FUNC
    - 

- **Undefined Symbols in Dynamic Binary** (`nm -u`)

    ```bash
    U __libc_start_main@GLIBC_2.34
    U errExit
    U open@GLIBC_2.2.5


    ```

    - `errExit` is flagged with a U (undefined), which confirms that app_dynamic depends on libtlpi.so to resolve this function call address at app runtime



## Makefile 

ran with 

```bash
make
```
added clean as well

```bash
make clean
```
file content:

```bash

CC = gcc
CFLAGS = -Wall -g


STATIC_LIB = libtlpi.a
SHARED_LIB = libtlpi.so
APP_STATIC = app_static
APP_DYNAMIC = app_dynamic

.PHONY: all clean analyze

all: $(APP_STATIC) $(APP_DYNAMIC) analyze

# create static library (.a) 
error_functions.o: error_functions.c
	$(CC) $(CFLAGS) -c error_functions.c -o error_functions.o

get_num.o: get_num.c
	$(CC) $(CFLAGS) -c get_num.c -o get_num.o

$(STATIC_LIB): error_functions.o get_num.o
	ar rcs $(STATIC_LIB) error_functions.o get_num.o

# create shared library (.so)

error_functions.pic.o: error_functions.c
	$(CC) $(CFLAGS) -fPIC -c error_functions.c -o error_functions.pic.o

get_num.pic.o: get_num.c
	$(CC) $(CFLAGS) -fPIC -c get_num.c -o get_num.pic.o

$(SHARED_LIB): error_functions.pic.o get_num.pic.o
	$(CC) -shared -o $(SHARED_LIB) error_functions.pic.o get_num.pic.o

# create apps
# app 1: main + static library
$(APP_STATIC): main.c $(STATIC_LIB)
	$(CC) $(CFLAGS) main.c -L. -ltlpi -o $(APP_STATIC)

# app 2: main & shared library (with runtime library path set to current folder)
$(APP_DYNAMIC): main.c $(SHARED_LIB)
	$(CC) $(CFLAGS) main.c -L. -ltlpi -Wl,-rpath,. -o $(APP_DYNAMIC)

# analysis printing
analyze: $(APP_STATIC) $(APP_DYNAMIC)
	@echo "----------------------------------------"
	@echo "-> comparing sizes (size tool)"
	@echo "----------------------------------------"
	size $(APP_STATIC) $(APP_DYNAMIC)
	@echo ""
	@echo "----------------------------------------"
	@echo "-> shared library symbols (readelf -s)"
	@echo "----------------------------------------"
	readelf -s $(SHARED_LIB) | grep -E "errExit|getInt"
	@echo ""
	@echo "----------------------------------------"
	@echo "-> undefined symbols in .so  (nm -u)"
	@echo "----------------------------------------"
	nm -u $(APP_DYNAMIC)

# clean rules
clean:
	rm -f *.o *.pic.o $(STATIC_LIB) $(SHARED_LIB) $(APP_STATIC) $(APP_DYNAMIC)


```


## Output 

- build:

    ![out](./make.png)

- clean:

    ![clean](./clean.png)