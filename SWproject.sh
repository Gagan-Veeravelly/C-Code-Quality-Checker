#!/bin/bash

# C Code Quality Checker

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 <file.c>"
    exit 1
fi

FILE="$1"
REPORT_FILE="${FILE}_report.txt"
FIXED_FILE="${FILE%.*}_fixed.c"

if [ ! -f "$FILE" ]; then
    echo "Error: File $FILE not found."
    exit 1
fi

echo "========================================" > "$REPORT_FILE"
echo " QUALITY REPORT FOR: $FILE" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

echo "Analyzing $FILE..."


awk_output=$(awk '
BEGIN {
    code_lines = 0;
    comment_lines = 0;
    blank_lines = 0;
}
{
    # Check if line is empty or just whitespace
    if ($0 ~ /^[[:space:]]*$/) {
        blank_lines++;
    }
    # Check if line starts with // or /* (allowing for indentation)
    else if ($0 ~ /^[[:space:]]*\/\// || $0 ~ /^[[:space:]]*\/\*/) {
        comment_lines++;
    }
    # Otherwise, it counts as code
    else {
        code_lines++;
    }
}
END {
    # Print the results in a format we can easily read or put in the report
    print "Total Lines: " NR;
    print "Code Lines:  " code_lines;
    print "Comments:    " comment_lines;
    print "Blank Lines: " blank_lines;
}
' "$FILE")

echo "[Metrics]" >> "$REPORT_FILE"
echo "$awk_output" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "[Include Analysis]" >> "$REPORT_FILE"

grep "^#include" "$FILE" | while read -r line; do
    
    libname=$(echo "$line" | sed -E 's/^#include [<>"]?([^.>"]+).*/\1/')

    count=$(grep -v "^#include" "$FILE" | grep -c "$libname")

    if [ "$count" -eq 0 ]; then
        echo "  [!] WARNING: Library '$libname' appears unused." >> "$REPORT_FILE"
    else
        echo "  [OK] Library '$libname' is used." >> "$REPORT_FILE"
    fi
done

echo "" >> "$REPORT_FILE"

sed -e 's/\t/    /g' \
    -e 's/,\([^ ]\)/, \1/g' \
    "$FILE" > "$FIXED_FILE"

echo "[Style Fixes]" >> "$REPORT_FILE"
echo "  Style issues were fixed automatically." >> "$REPORT_FILE"
echo "  Fixed version saved to: $FIXED_FILE" >> "$REPORT_FILE"

# Final Output to Console
cat "$REPORT_FILE"
echo "----------------------------------------"
echo "Report saved to $REPORT_FILE"