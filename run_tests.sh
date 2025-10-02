#!/bin/bash

PURPLE='\033[0;35m'
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NeutralColor='\033[0m'

CONFIG_FILE="./test_runner.config"

# Load configuration file
load_config() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo -e "${RED}Error: Configuration file '$CONFIG_FILE' not found!${NeutralColor}"
        exit 1
    fi
    source "$CONFIG_FILE"
}

run_single_test() {
    local program=$1
    local test_folder=$2
    local index=$3
    local show_diff=$4

    local input_file="$test_folder/input_${index}.txt"
    local expected_output="$test_folder/output_${index}.txt"

    if [ ! -f "$input_file" ] || [ ! -f "$expected_output" ]; then
        echo -e "${YELLOW}Skipping test $index in $program: Missing input or output file.${NeutralColor}"
        return
    fi

    local temp_output
    temp_output=$(mktemp)

    start_time=$(date +%s%N)
    python3.10 "$program" < "$input_file" > "$temp_output" 2>/dev/null
    end_time=$(date +%s%N)

    runtime=$(( (end_time - start_time) / 1000000 ))

    diff_count=$(diff "$temp_output" "$expected_output" | grep "^>" | wc -l)

    if [ "$diff_count" -eq 0 ] && [ "$runtime" -le "$MAX_RUNTIME" ]; then
        result="${GREEN}PASSED${NeutralColor}"
    else
        fail_reason=""
        if [ "$runtime" -gt "$MAX_RUNTIME" ]; then
            fail_reason="${fail_reason}Runtime exceeded (${runtime}ms) "
        fi
        if [ "$diff_count" -gt 0 ]; then
            if [ "$diff_count" -gt 1 ]; then
                fail_reason="${fail_reason}Output difference (${diff_count} lines) "
            else
                fail_reason="${fail_reason}Output difference (${diff_count} line) "
            fi
        fi
        result="${RED}FAILED: $fail_reason${NeutralColor}"
    fi

    echo -e "Test $index ($program): $result (Runtime: ${runtime}ms)"

    if [ "$show_diff" == "--showdiff" ] && [ "$diff_count" -gt 0 ]; then
        echo -e "${YELLOW}Diff between expected and actual output:${NeutralColor}"
        diff "$temp_output" "$expected_output" | sed 's/^/> /'
    fi

    rm "$temp_output"
}

run_all_tests_for_program() {
    local program=$1
    local test_folder=$2
    local show_diff=$3

    echo -e "${PURPLE}Running tests for $program @ '$test_folder'${NeutralColor}"
    echo "====================================="

    input_files=($(ls "$test_folder"/input_*.txt | sort -V))
    
    for input_file in "${input_files[@]}"; do
        filename=$(basename "$input_file")
        index="${filename#input_}"
        index="${index%.txt}"
        run_single_test "$program" "$test_folder" "$index" "$show_diff"
    done

    echo "====================================="
    echo "All tests completed for $program."
    echo
}

# Main
main() {
    load_config

    # Check if we want to run only a single test
    if [ "$1" == "--test" ] && [ ! -z "$2" ]; then
        run_single_test "$PROGRAM_1" "$TESTS_FOLDER_1" "$2" "$3"
        run_single_test "$PROGRAM_2" "$TESTS_FOLDER_2" "$2" "$3"
    else
        run_all_tests_for_program "$PROGRAM_1" "$TESTS_FOLDER_1" "$1"
        run_all_tests_for_program "$PROGRAM_2" "$TESTS_FOLDER_2" "$1"
    fi
}

# Execute main
main "$@"
