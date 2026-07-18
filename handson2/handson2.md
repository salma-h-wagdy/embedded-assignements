#

## Handson steps required :


- Create Directory called test on the Desktop .
- Create another 2 Directories testa, testb in test.
- Create file in testa called testa.txt.
- Edit it so it contains "Hello World“.
- Copy it to testb.
- Display the content of the file on the terminal .
- Create a program that print the value of specific Environment variable of your definition


## Steps 

```bash
mkdir test

mkdir test/testa

mkdir test/testb

touch test/testa/testa.txt

nano test/testa/testa.txt


```

- testa.txt content:

```bash
Hello World :D
```

-then 

```bash
cp test/testa/testa.txt test/testb

cat test/testbesta.txt


```

- for env printing part:

```bash
nano print_env.sh

```

- `print_env.sh` content

```bash
##!/bin/bash

   if [ -z "$HELLO" ]; then
       echo "the env var 'HELLO' isn't set"
   else
       echo "The value of 'HELLO' is: $HELLO"
   fi

```

- then :
```bash
export HELLO=hello

chmod u+x print_env.sh 

./print_env.sh
```

## Output

![ss1](./6.png)
![ss2](./nano.png)
![ss3](./print_sh.png)
![ss4](./print.png)
