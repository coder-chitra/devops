
#!/bin/bash

check_prime()
{
    num=$1

    if (( num <= 1 ))
    then
        echo "$num is not prime"
        return
    fi

    for ((i=2; i*i<=num; i++))
    do
        if (( num % i == 0 ))
        then
            echo "$num is not prime"
            return
        fi
    done

    echo "$num is prime"
}

read -p "Enter a number: " n

check_prime "$n"
