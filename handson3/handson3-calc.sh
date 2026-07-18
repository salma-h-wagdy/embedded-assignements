# !/bin/bash

expression="$*"

#validate input
if [[ "$expression" =~ [^0-9\ .+\*/-] ]]; then
    echo "Invalid characters detected, only numbers and +/- are allowed"
    exit 1
fi
# 2>&1 to catch errors by redirecting htem to regular ouput for easier printing
# from: https://tecadmin.net/io-redirection-operator-in-bash/ , https://linuxconfig.org/bash-script-error-handling-try-catch-in-bash

result=$(echo "scale=2; $expression" | bc 2>&1)

if [[ $result == *"error"* ]] || [[ $result == *"Error"* ]]; then
    echo "Invalid input, please ensure your format is correct (e.g.,  1 + 5 - 2 - 3 + 4 )"
else
    echo "Expression: $expression"
    echo "Result: $result"
fi


# echo "Enter number of parameters"
# read param
# for ((num=0;num<param;num++))
# do
# echo "Enter number : "
# read no$num
# done


# echo "Enter Choice :"
# echo "1. Addition"
# echo "2. Subtraction"
# echo "3. Multiplication"
# echo "4. Division"
# read ch


# case $ch in
#   1)res=`for(num=0;num<param;num++) do echo $a + $b | bc`
#   ;;
#   2)res=`echo $a - $b | bc`
#   ;;
#   3)res=`echo $a \* $b | bc`
#   ;;
#   4)res=`echo "scale=2; $a / $b" | bc`
#   ;;
# esac
# echo "Result : $res"