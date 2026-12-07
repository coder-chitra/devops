
#!/bin/bash

echo "Average Salary by Department:"

awk -F',' '
NR>1 {
    total[$2] += $3
    count[$2]++
}
END {
    for (dept in total)
        print dept, "Average Salary:", total[dept]/count[dept]
}
' employees.csv

echo ""
echo "Employees working more than 5 years:"

awk -F',' -v current="$(date +%s)" '
NR>1 {
    cmd = "date -d \"" $4 "\" +%s"
    cmd | getline join
    close(cmd)

    years = (current-join)/(365*24*60*60)

    if (years > 5)
        print $1, $2, $4
}
' employees.csv
