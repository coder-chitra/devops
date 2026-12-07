
#!/bin/bash

read -p "Enter number of iterations: " n

for ((i=1; i<=n; i++))
do
    cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}')
    cpu=${cpu%%%}

    echo "Current CPU Usage: $cpu%"

    if (( $(echo "$cpu < 10" | bc -l) ))
    then
        echo "CPU below 10%, skipping..."
        continue
    fi

    if (( $(echo "$cpu > 90" | bc -l) ))
    then
        echo "CPU above 90%, stopping..."
        break
    fi

    echo "Iteration $i : CPU Usage = $cpu%" >> cpu_log.txt
done

echo "Final CPU Log:"
cat cpu_log.txt