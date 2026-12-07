
#!/bin/bash

read -p "Enter hostname or IP: " host

filename="network_log.txt"
timestamp=$(date)

if ping -c 1 -W 2 "$host" > /dev/null 2>&1
then
    echo "SUCCESS: $host is reachable at $timestamp" >> "/home/$USER/$filename"
else
    echo "FAILURE: $host is unreachable at $timestamp" >> "/home/$USER/$filename"
fi

cat "/home/$USER/$filename"