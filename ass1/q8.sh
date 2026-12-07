
#!/bin/bash

read -p "Enter directory path: " dir

size=$(du -sm "$dir" | awk '{print $1}')

if (( size > 500 ))
then
    echo "WARNING: Directory size is ${size}MB at $(date)" >> "/home/$USER/size_log.txt"
else
    echo "Directory size is normal: ${size}MB"
fi
