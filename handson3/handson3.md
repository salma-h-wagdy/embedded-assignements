# Simple calculator using bash script

## Requirements 
Write a simple calculator using bash script which:


- Perform addition and subtraction operations on n parameters.
- Detects the invalid inputs of the user.
- Use 3 test cases to test your calculator, take a screenshot of each step  and comment on each of them.


Input example: bash test.sh 1 + 5 - 2 - 3 + 4


## Steps followed:

- installed "bc" on my machine
- wrote the code with error handling for incorrect input 
```
    # !/bin/bash

    expression="$*"

    # 2>&1 to catch errors by redirecting htem to regular ouput for easier printing
    # from: https://tecadmin.net/io-redirection-operator-in-bash/ , https://linuxconfig.org/bash-script-error-handling-try-catch-in-bash
    result=$(echo "scale=2; $expression" | bc 2>&1)

    if [[ $result == *"error"* ]] || [[ $result == *"Error"* ]]; then
        echo "Invalid input, please ensure your format is correct (e.g.,  1 + 5 - 2 - 3 + 4 )"
    else
        echo "Expression: $expression"
        echo "Result: $result"
    fi

```
- set the file permissions to execute 
```
chmod a+x handson3-calc.sh
```
- tested these cases
  - 1 + 5 - 2 - 3 + 4
    - Result: 5
  - 3+4-9*10
    - Result: -83
  - 10.5 + 2.1
    - Result: 12.6
  - 10 + incorrect
    - Result: 10
- this final test was incorrect so i needed to add a regex check before calculation
- added multiplication , division later as bc can calculate them as well
```
if [[ "$expression" =~ [^0-9\ .+\*/-] ]]; then
    echo "Invalid characters detected, only numbers and +/- are allowed"
    exit 1
fi   
```

- now when i tested final test case again it displayed:
  - Invalid characters detected, only numbers and +/- are allowed


## Final 3 test cases 
- 3+4-9*10
  - Result: -83
- 10.5 + 2.1
  - Result: 12.6
- 10 + incorrect
  - Invalid characters detected, only numbers and +/- are allowed
  
![output](output.png)