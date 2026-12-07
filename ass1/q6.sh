
#!/bin/bash

echo "Extracted Log Information"

grep -E '([0-9]{1,3}\.){3}[0-9]{1,3}' sample.log |
while read line
do
    ip=$(echo "$line" | awk '{print $1}')

    if [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]
    then
        valid=1

        for part in ${ip//./ }
        do
            if (( part > 255 ))
            then
                valid=0
            fi
        done

        if (( valid == 1 ))
        then
            echo "$line"
        fi
    fi
done
