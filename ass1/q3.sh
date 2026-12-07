
#!/bin/bash

directory=$1
report="error_report.txt"

echo "Error Report" > "$report"

find "$directory" -type f -name "*.txt" | while read file
do
    count=$(grep -ic "error" "$file")
    echo "$file : $count errors" >> "$report"
done

cat "$report"