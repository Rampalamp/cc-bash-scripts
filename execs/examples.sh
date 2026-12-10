#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# 1. Safety settings
# ---------------------------------------------------------------------------
# -e          exit immediately if a command fails
# -u          treat unset variables as an error
# -o pipefail a pipeline fails if ANY command in it fails
set -euo pipefail

# ---------------------------------------------------------------------------
# 2. Variables
# ---------------------------------------------------------------------------
user_name="Sam"                  # no spaces around the = sign
file_count=3                     # all variables are strings; numbers are used in numeric contexts
readonly MAX_RETRIES=5           # readonly = constant, cannot be changed later

echo "Hello, $user_name"         # always quote variables to prevent word splitting
echo "${user_name}_backup"       # braces are needed when text follows the name

current_date=$(date +%F)         # command substitution: store a command's output
echo "Today is $current_date"

default_port=${PORT:-8080}       # use $PORT if set, otherwise 8080
echo "Port: $default_port"

# ---------------------------------------------------------------------------
# 3. Printing
# ---------------------------------------------------------------------------
echo "Plain line"
printf "Name: %s, Count: %d\n" "$user_name" "$file_count"   # %s string, %d integer
echo "This goes to stderr (standard error)" >&2

# ---------------------------------------------------------------------------
# 4. Input (only prompt when a person is actually typing at a terminal)
# ---------------------------------------------------------------------------
if [[ -t 0 ]]; then              # -t 0 = standard input is a terminal
    read -r -p "Enter a name (or press Enter for default): " entered_name
    entered_name=${entered_name:-visitor}
else
    entered_name="visitor"
fi
echo "Entered name: $entered_name"

# ---------------------------------------------------------------------------
# 5. Script arguments
# ---------------------------------------------------------------------------
echo "Script name: $0"
echo "Argument count: $#"
echo "First argument: ${1:-<none given>}"   # ${1:-...} avoids an error under set -u

# "$@" expands to every argument, each kept as a separate word
for argument in "$@"; do
    echo "  argument: $argument"
done

# ---------------------------------------------------------------------------
# 6. Conditions
# ---------------------------------------------------------------------------
# Use [[ ]] (Bash's improved test) rather than [ ].
if [[ "$file_count" -gt 5 ]]; then
    echo "more than five"
elif [[ "$file_count" -eq 3 ]]; then
    echo "exactly three"
else
    echo "something else"
fi

# Numeric operators: -eq equal, -ne not equal, -lt less than,
#                    -le less or equal, -gt greater than, -ge greater or equal
# Arithmetic condition using (( )):
if (( file_count > 2 )); then
    echo "file_count is greater than two"
fi

# String and file tests
sample_text="hello world"
[[ -n "$sample_text" ]] && echo "string is not empty"     # -z is the opposite (empty)
[[ "$sample_text" == hello* ]] && echo "starts with hello" # pattern match (no quotes on pattern)
[[ "$sample_text" =~ ^h.*d$ ]] && echo "regex matched"     # =~ regular expression match
[[ -d "/tmp" ]] && echo "/tmp is a directory"              # -f = regular file, -e = exists

# Combine tests: && (and), || (or), ! (not)
if [[ "$file_count" -ge 1 && "$user_name" != "Nobody" ]]; then
    echo "combined condition is true"
fi

# case: match one value against several patterns
command_name="start"
case "$command_name" in
    start)       echo "starting" ;;
    stop|halt)   echo "stopping" ;;        # | means "or"
    *)           echo "unknown command" ;; # * is the default
esac

# ---------------------------------------------------------------------------
# 7. Loops
# ---------------------------------------------------------------------------
# Loop over a list
for number in 1 2 3; do
    echo "list item: $number"
done

# C-style loop
for ((index = 0; index < 3; index++)); do
    echo "index: $index"
done

# Loop over a range (brace expansion)
for number in {1..3}; do
    echo "range: $number"
done

# while loop (use counter=$((counter + 1)); a bare ((counter++)) returns
# status 1 when counter is 0, which would trip set -e)
counter=0
while (( counter < 3 )); do
    echo "while counter: $counter"
    counter=$((counter + 1))
done

# until loop: runs until the condition becomes true
until (( counter == 0 )); do
    counter=$((counter - 1))
done
echo "until loop finished, counter: $counter"

# break exits a loop, continue skips to the next iteration
for number in 1 2 3 4 5; do
    if (( number == 2 )); then continue; fi
    if (( number == 4 )); then break; fi
    echo "break/continue demo: $number"
done

# Read text line by line
# IFS= keeps leading/trailing whitespace, -r keeps backslashes literal
while IFS= read -r line; do
    echo "line: $line"
done <<EOF
first line
second line
EOF

# ---------------------------------------------------------------------------
# 8. Indexed arrays
# ---------------------------------------------------------------------------
fruits=("apple" "banana" "cherry")
echo "First fruit: ${fruits[0]}"
echo "All fruits: ${fruits[@]}"
echo "Number of fruits: ${#fruits[@]}"
fruits+=("date")                                  # append an element
echo "Slice (start 1, length 2): ${fruits[@]:1:2}"

for fruit in "${fruits[@]}"; do                   # quote to keep elements with spaces intact
    echo "fruit: $fruit"
done

# ---------------------------------------------------------------------------
# 9. Associative arrays (key/value, like a dictionary; needs Bash 4+)
# ---------------------------------------------------------------------------
declare -A ages
ages[alice]=30
ages[bob]=25

echo "Alice is ${ages[alice]}"
for person in "${!ages[@]}"; do                   # ${!array[@]} = all keys
    echo "$person is ${ages[$person]}"
done
[[ -v ages[carol] ]] || echo "carol is not a key"  # -v tests whether a key exists

# ---------------------------------------------------------------------------
# 10. Functions
# ---------------------------------------------------------------------------
greet_user() {
    local greeting_name="$1"       # local keeps the variable inside the function
    echo "Hello from a function, $greeting_name"
}
greet_user "Sam"

add_numbers() {
    local first_number="$1"
    local second_number="$2"
    echo $(( first_number + second_number ))      # functions "return" data by printing it
}
sum_result=$(add_numbers 4 6)                     # capture the printed output
echo "Sum: $sum_result"

is_even() {
    (( $1 % 2 == 0 ))                             # exit status becomes the return value
}
if is_even 8; then echo "8 is even"; fi           # status 0 = true, non-zero = false

# ---------------------------------------------------------------------------
# 11. Strings
# ---------------------------------------------------------------------------
text="Hello World"
echo "Length: ${#text}"
echo "Substring (start 0, length 5): ${text:0:5}"
echo "Replace first match: ${text/World/Bash}"
echo "Replace all matches: ${text//o/0}"
echo "Uppercase: ${text^^}"
echo "Lowercase: ${text,,}"

file_path="/home/user/report.txt"
echo "Without directory: ${file_path##*/}"        # strip longest match from the front
echo "Without extension: ${file_path%.*}"         # strip shortest match from the end

# ---------------------------------------------------------------------------
# 12. Arithmetic (integers only; use bc or awk for decimals)
# ---------------------------------------------------------------------------
product=$(( 6 * 7 ))
echo "6 * 7 = $product"
echo "Remainder of 17 / 5 = $(( 17 % 5 ))"
total=10
(( total += 5 ))                                  # compound assignment
echo "Total: $total"

# ---------------------------------------------------------------------------
# 13. Exit codes and command chaining
# ---------------------------------------------------------------------------
true && echo "runs because the first command succeeded"
false || echo "runs because the first command failed"

if grep -q "hello" <<< "$sample_text"; then       # <<< feeds a string to standard input
    echo "grep found a match (exit status 0)"
fi

# With set -e, a failing command ends the script. To handle failure yourself:
if ! ls /path/that/does/not/exist &> /dev/null; then
    echo "ls failed, handled gracefully"
fi

# ---------------------------------------------------------------------------
# 14. Redirection and pipes
# ---------------------------------------------------------------------------
temporary_file=$(mktemp)                          # safe temporary file
trap 'rm -f "$temporary_file"' EXIT               # trap: run cleanup when the script exits

echo "first line" > "$temporary_file"             # > overwrite
echo "second line" >> "$temporary_file"           # >> append
cat "$temporary_file"

ls /path/that/does/not/exist 2> /dev/null || true # 2> redirects standard error
printf "b\na\nc\n" | sort | head -n 2             # | pipes output into the next command

# ---------------------------------------------------------------------------
# 15. Here-document (multi-line text)
# ---------------------------------------------------------------------------
cat <<EOF
Hello, $user_name. Variables expand inside an unquoted here-document.
Today is $current_date.
EOF

# ---------------------------------------------------------------------------
# 16. Useful extras
# ---------------------------------------------------------------------------
# Check that a required command exists
if command -v gcc > /dev/null; then
    echo "gcc is installed"
else
    echo "gcc is not installed"
fi

# Subshell: changes inside ( ) do not affect the rest of the script
( cd /tmp && echo "inside subshell, in: $PWD" )
echo "outside subshell, still in: $PWD"

# Exit with a status: 0 = success, 1-255 = failure
exit 0