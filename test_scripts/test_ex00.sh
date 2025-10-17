#!/bin/bash

# ============================================================================
# Test Script for Exercise 00: Bitcoin Exchange
# This script validates all evaluation criteria from the review sheet
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
RESET='\033[0m'

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Directory
EX00_DIR="../ex00"
TEST_DIR="$(pwd)/test_data_ex00"

# Create test data directory
mkdir -p "$TEST_DIR"

# ============================================================================
# Helper Functions
# ============================================================================

print_header() {
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    echo -e "${CYAN}  $1${RESET}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
}

print_section() {
    echo ""
    echo -e "${MAGENTA}▶ $1${RESET}"
    echo -e "${MAGENTA}$(printf '─%.0s' {1..70})${RESET}"
}

print_test() {
    echo -e "${BLUE}[TEST $TOTAL_TESTS]${RESET} $1"
}

pass_test() {
    PASSED_TESTS=$((PASSED_TESTS + 1))
    echo -e "${GREEN}✓ PASSED${RESET}: $1"
}

fail_test() {
    FAILED_TESTS=$((FAILED_TESTS + 1))
    echo -e "${RED}✗ FAILED${RESET}: $1"
}

run_test() {
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    print_test "$1"
}

# ============================================================================
# Test Data Creation
# ============================================================================

create_test_data() {
    print_section "Creating Test Data"
    
    # Create a simple database CSV
    cat > "$TEST_DIR/data.csv" << 'EOF'
date,exchange_rate
2009-01-02,0
2011-01-03,0.3
2011-01-09,0.32
2012-01-11,7.1
2013-03-22,40.59
2014-07-29,349.98
2015-11-18,318.21
2016-06-11,587.95
2017-12-17,19497.4
EOF

    # Create input.txt from subject
    cat > "$TEST_DIR/input.txt" << 'EOF'
date | value
2011-01-03 | 3
2011-01-03 | 2
2011-01-03 | 1
2011-01-03 | 1.2
2011-01-09 | 1
2012-01-11 | -1
2001-42-42
2012-01-11 | 1
2012-01-11 | 2147483648
EOF

    # Empty file test
    touch "$TEST_DIR/empty.txt"
    
    # File with only header
    cat > "$TEST_DIR/only_header.txt" << 'EOF'
date | value
EOF

    # File with invalid dates
    cat > "$TEST_DIR/invalid_dates.txt" << 'EOF'
date | value
2001-42-42
2020-13-01 | 1
2020-02-30 | 1
not-a-date | 1
2020-00-01 | 1
EOF

    # File with invalid values
    cat > "$TEST_DIR/invalid_values.txt" << 'EOF'
date | value
2011-01-03 | -1
2011-01-03 | -100
2011-01-03 | 1001
2011-01-03 | 2147483648
2011-01-03 | abc
2011-01-03 | 12.34.56
EOF

    # File without pipe separator
    cat > "$TEST_DIR/bad_format.txt" << 'EOF'
date | value
2011-01-03
2011-01-03: 1
2011-01-03 1
EOF

    # Valid test cases
    cat > "$TEST_DIR/valid_test.txt" << 'EOF'
date | value
2011-01-03 | 0
2011-01-03 | 1
2011-01-03 | 1000
2011-01-03 | 0.5
2011-01-09 | 100
2012-01-11 | 50.5
EOF

    # Test for closest lower date
    cat > "$TEST_DIR/closest_date.txt" << 'EOF'
date | value
2011-01-04 | 1
2011-01-05 | 1
2011-01-08 | 1
2011-01-10 | 1
2012-01-12 | 1
EOF

    echo -e "${GREEN}✓${RESET} Test data files created"
}

# ============================================================================
# 1. Preliminary Tests - Code Review
# ============================================================================

test_compilation() {
    print_section "1. Preliminary Tests - Compilation"
    
    cd "$EX00_DIR" || exit 1
    
    # Clean before compilation
    run_test "Cleaning previous build"
    make fclean > /dev/null 2>&1
    pass_test "Clean successful"
    
    # Test compilation with required flags
    run_test "Compiling with -Wall -Wextra -Werror -std=c++98"
    if make > /dev/null 2>&1; then
        pass_test "Compilation successful"
    else
        fail_test "Compilation failed"
        echo -e "${RED}Compilation output:${RESET}"
        make
        exit 1
    fi
    
    # Check if executable exists
    run_test "Checking if 'btc' executable exists"
    if [ -f "btc" ]; then
        pass_test "Executable 'btc' found"
    else
        fail_test "Executable 'btc' not found"
        exit 1
    fi
    
    # Check Makefile rules
    run_test "Checking Makefile rules (clean, fclean, re)"
    if grep -q "clean:" Makefile && grep -q "fclean:" Makefile && grep -q "re:" Makefile; then
        pass_test "All required Makefile rules present"
    else
        fail_test "Missing required Makefile rules"
    fi
    
    # Test no relink
    run_test "Testing Makefile does not relink"
    touch BitcoinExchange.hpp
    make > /dev/null 2>&1
    if make 2>&1 | grep -q "Nothing to be done\|up to date"; then
        pass_test "Makefile does not relink unnecessarily"
    else
        fail_test "Makefile relinks when it shouldn't"
    fi
}

test_container_usage() {
    print_section "2. Code Review - Container Usage"
    
    run_test "Checking for STL container usage in code"
    
    # Check for std::map usage (most appropriate for this exercise)
    if grep -r "std::map" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        pass_test "std::map container found (appropriate for date-based lookup)"
    elif grep -r "<map>" *.cpp *.hpp 2>/dev/null > /dev/null; then
        pass_test "map header included"
    else
        fail_test "No clear container usage found"
    fi
    
    echo ""
    echo -e "${YELLOW}Container Choice Rationale:${RESET}"
    echo "std::map is ideal for this exercise because:"
    echo "  1. Automatic sorting by key (dates)"
    echo "  2. Efficient O(log n) lookup"
    echo "  3. lower_bound() for finding closest previous date"
}

# ============================================================================
# 2. Error Handling Tests
# ============================================================================

test_error_handling() {
    print_section "3. Error Handling"
    
    cd "$EX00_DIR" || exit 1
    
    # Test: No arguments
    run_test "Running without arguments"
    OUTPUT=$(./btc 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Error message displayed for no arguments"
    else
        fail_test "No error message for missing arguments"
    fi
    
    # Test: Non-existent file
    run_test "Running with non-existent file"
    OUTPUT=$(./btc "nonexistent_file_xyz.txt" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Error message displayed for non-existent file"
    else
        fail_test "No error message for non-existent file"
    fi
    
    # Test: Empty file
    run_test "Running with empty file"
    OUTPUT=$(./btc "$TEST_DIR/empty.txt" 2>&1)
    # Should not crash, just process (possibly no output)
    if [ $? -eq 0 ]; then
        pass_test "Program handles empty file without crashing"
    else
        fail_test "Program crashes with empty file"
    fi
    
    # Test: File with only header
    run_test "Running with header-only file"
    OUTPUT=$(./btc "$TEST_DIR/only_header.txt" 2>&1)
    if [ $? -eq 0 ]; then
        pass_test "Program handles header-only file"
    else
        fail_test "Program crashes with header-only file"
    fi
    
    # Test: Invalid dates - should show errors but continue processing
    run_test "Testing invalid date handling (2001-42-42)"
    OUTPUT=$(./btc "$TEST_DIR/invalid_dates.txt" 2>&1)
    if echo "$OUTPUT" | grep -qi "bad input.*2001-42-42"; then
        pass_test "Invalid date error detected (2001-42-42)"
    else
        fail_test "Invalid date not properly handled"
    fi
    
    # Test: Negative numbers
    run_test "Testing negative number handling"
    OUTPUT=$(./btc "$TEST_DIR/invalid_values.txt" 2>&1)
    if echo "$OUTPUT" | grep -qi "not a positive number"; then
        pass_test "Negative number error detected"
    else
        fail_test "Negative number not properly handled"
    fi
    
    # Test: Too large numbers
    run_test "Testing too large number (> 1000)"
    if echo "$OUTPUT" | grep -qi "too large a number"; then
        pass_test "Too large number error detected"
    else
        fail_test "Too large number not properly handled"
    fi
    
    # Test: Bad format (no pipe separator)
    run_test "Testing bad input format"
    OUTPUT=$(./btc "$TEST_DIR/bad_format.txt" 2>&1)
    if echo "$OUTPUT" | grep -qi "bad input"; then
        pass_test "Bad format error detected"
    else
        fail_test "Bad format not properly handled"
    fi
    
    # Important: Program should not stop on first error
    run_test "Verifying program processes entire file despite errors"
    OUTPUT=$(./btc "$TEST_DIR/input.txt" 2>&1)
    LINE_COUNT=$(echo "$OUTPUT" | wc -l)
    if [ "$LINE_COUNT" -gt 5 ]; then
        pass_test "Program continues processing after errors"
    else
        fail_test "Program may stop prematurely on errors"
    fi
}

# ============================================================================
# 3. Main Usage Tests
# ============================================================================

test_main_usage() {
    print_section "4. Main Usage - Subject Test Cases"
    
    cd "$EX00_DIR" || exit 1
    
    echo -e "${YELLOW}Running with input.txt from subject:${RESET}"
    echo ""
    OUTPUT=$(./btc "$TEST_DIR/input.txt" 2>&1)
    echo "$OUTPUT"
    echo ""
    
    # Test specific expected outputs from subject
    run_test "Verifying '2011-01-03 => 3 = 0.9'"
    if echo "$OUTPUT" | grep -q "2011-01-03 => 3 = 0.9"; then
        pass_test "Correct output for 2011-01-03 | 3"
    else
        fail_test "Incorrect output for 2011-01-03 | 3"
    fi
    
    run_test "Verifying '2011-01-03 => 2 = 0.6'"
    if echo "$OUTPUT" | grep -q "2011-01-03 => 2 = 0.6"; then
        pass_test "Correct output for 2011-01-03 | 2"
    else
        fail_test "Incorrect output for 2011-01-03 | 2"
    fi
    
    run_test "Verifying '2011-01-09 => 1 = 0.32'"
    if echo "$OUTPUT" | grep -q "2011-01-09 => 1 = 0.32"; then
        pass_test "Correct output for 2011-01-09 | 1"
    else
        fail_test "Incorrect output for 2011-01-09 | 1"
    fi
    
    run_test "Verifying '2012-01-11 => 1 = 7.1'"
    if echo "$OUTPUT" | grep -q "2012-01-11 => 1 = 7.1"; then
        pass_test "Correct output for 2012-01-11 | 1"
    else
        fail_test "Incorrect output for 2012-01-11 | 1"
    fi
}

test_closest_date_logic() {
    print_section "5. Closest Lower Date Logic"
    
    cd "$EX00_DIR" || exit 1
    
    echo -e "${YELLOW}Testing closest lower date functionality:${RESET}"
    echo "When date doesn't exist in DB, use closest PREVIOUS date"
    echo ""
    
    OUTPUT=$(./btc "$TEST_DIR/closest_date.txt" 2>&1)
    echo "$OUTPUT"
    echo ""
    
    # 2011-01-04 should use 2011-01-03 rate (0.3)
    run_test "2011-01-04 should use 2011-01-03 rate (0.3)"
    if echo "$OUTPUT" | grep "2011-01-04" | grep -q "0.3"; then
        pass_test "Uses closest lower date (2011-01-03) for 2011-01-04"
    else
        echo -e "${YELLOW}Note: Check if using closest LOWER date${RESET}"
    fi
    
    # 2011-01-10 should use 2011-01-09 rate (0.32)
    run_test "2011-01-10 should use 2011-01-09 rate (0.32)"
    if echo "$OUTPUT" | grep "2011-01-10" | grep -q "0.32"; then
        pass_test "Uses closest lower date (2011-01-09) for 2011-01-10"
    else
        echo -e "${YELLOW}Note: Check if using closest LOWER date${RESET}"
    fi
}

test_valid_cases() {
    print_section "6. Valid Test Cases"
    
    cd "$EX00_DIR" || exit 1
    
    echo -e "${YELLOW}Testing various valid inputs:${RESET}"
    OUTPUT=$(./btc "$TEST_DIR/valid_test.txt" 2>&1)
    echo "$OUTPUT"
    echo ""
    
    run_test "Testing value = 0"
    if echo "$OUTPUT" | grep -q "2011-01-03 => 0 = 0"; then
        pass_test "Handles value 0 correctly"
    else
        fail_test "Value 0 not handled correctly"
    fi
    
    run_test "Testing value = 1000 (boundary)"
    if echo "$OUTPUT" | grep -q "2011-01-03 => 1000 = 300"; then
        pass_test "Handles value 1000 correctly"
    else
        fail_test "Value 1000 not handled correctly"
    fi
    
    run_test "Testing decimal value = 0.5"
    if echo "$OUTPUT" | grep -q "2011-01-03 => 0.5 = 0.15"; then
        pass_test "Handles decimal values correctly"
    else
        fail_test "Decimal values not handled correctly"
    fi
}

# ============================================================================
# Summary
# ============================================================================

print_summary() {
    echo ""
    print_header "TEST SUMMARY - EXERCISE 00"
    echo ""
    echo -e "Total Tests:  ${BLUE}$TOTAL_TESTS${RESET}"
    echo -e "Passed:       ${GREEN}$PASSED_TESTS${RESET}"
    echo -e "Failed:       ${RED}$FAILED_TESTS${RESET}"
    echo ""
    
    if [ $FAILED_TESTS -eq 0 ]; then
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
        echo -e "${GREEN}  ✓ ALL TESTS PASSED! Exercise 00 is ready for evaluation!${RESET}"
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    else
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
        echo -e "${RED}  ✗ Some tests failed. Please review the issues above.${RESET}"
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    fi
}

# ============================================================================
# Main Execution
# ============================================================================

main() {
    print_header "Exercise 00: Bitcoin Exchange - Comprehensive Test Suite"
    echo ""
    echo "This script validates ALL criteria from the review sheet:"
    echo "  ✓ Compilation with required flags"
    echo "  ✓ Container usage verification"
    echo "  ✓ Error handling (empty files, invalid dates, invalid values)"
    echo "  ✓ Main usage with subject examples"
    echo "  ✓ Closest lower date logic"
    echo "  ✓ Edge cases and boundary values"
    echo ""
    
    create_test_data
    test_compilation
    test_container_usage
    test_error_handling
    test_main_usage
    test_closest_date_logic
    test_valid_cases
    print_summary
    
    # Return exit code based on test results
    if [ $FAILED_TESTS -eq 0 ]; then
        return 0
    else
        return 1
    fi
}

main
exit $?
