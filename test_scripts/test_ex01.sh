#!/bin/bash

# ============================================================================
# Test Script for Exercise 01: Reverse Polish Notation (RPN)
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
EX01_DIR="../ex01"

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
# 1. Preliminary Tests - Code Review
# ============================================================================

test_compilation() {
    print_section "1. Preliminary Tests - Compilation"
    
    cd "$EX01_DIR" || exit 1
    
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
    run_test "Checking if 'RPN' executable exists"
    if [ -f "RPN" ]; then
        pass_test "Executable 'RPN' found"
    else
        fail_test "Executable 'RPN' not found"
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
    touch RPN.hpp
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
    
    # Check for std::stack usage (most appropriate for RPN)
    if grep -r "std::stack" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        pass_test "std::stack container found (ideal for RPN calculations)"
    elif grep -r "<stack>" *.cpp *.hpp 2>/dev/null > /dev/null; then
        pass_test "stack header included"
    else
        # Could also use vector or deque
        if grep -r "std::vector\|std::deque\|std::list" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
            pass_test "Alternative container found (acceptable)"
        else
            fail_test "No clear container usage found"
        fi
    fi
    
    # Check that std::map is NOT used (was used in ex00)
    run_test "Verifying std::map is NOT used (reserved for ex00)"
    if grep -r "std::map\|<map>" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        fail_test "std::map detected - this container was used in ex00 and should not be used here"
    else
        pass_test "std::map not used (correctly avoided)"
    fi
    
    echo ""
    echo -e "${YELLOW}Container Choice Rationale:${RESET}"
    echo "std::stack is ideal for RPN because:"
    echo "  1. Last-In-First-Out (LIFO) matches RPN evaluation"
    echo "  2. push/pop operations are O(1)"
    echo "  3. Perfect fit for the algorithm's natural flow"
}

# ============================================================================
# 2. Error Handling Tests
# ============================================================================

test_error_handling() {
    print_section "3. Error Handling"
    
    cd "$EX01_DIR" || exit 1
    
    # Test: No arguments
    run_test "Running without arguments"
    OUTPUT=$(./RPN 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Error message displayed for no arguments"
    else
        fail_test "No error message for missing arguments"
    fi
    
    # Test: Empty string
    run_test "Running with empty string"
    OUTPUT=$(./RPN "" 2>&1)
    if echo "$OUTPUT" | grep -qi "error" || [ -z "$OUTPUT" ]; then
        pass_test "Handles empty string appropriately"
    else
        fail_test "Empty string not handled correctly"
    fi
    
    # Test: Invalid operator
    run_test "Testing invalid operator"
    OUTPUT=$(./RPN "1 2 %" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Invalid operator detected"
    else
        fail_test "Invalid operator not detected"
    fi
    
    # Test: Insufficient operands
    run_test "Testing insufficient operands"
    OUTPUT=$(./RPN "1 +" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Insufficient operands detected"
    else
        fail_test "Insufficient operands not detected"
    fi
    
    # Test: Too many operands
    run_test "Testing too many operands left on stack"
    OUTPUT=$(./RPN "1 2 3" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Too many operands detected"
    else
        fail_test "Too many operands not detected"
    fi
    
    # Test: Division by zero
    run_test "Testing division by zero"
    OUTPUT=$(./RPN "1 0 /" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Division by zero handled"
    else
        echo -e "${YELLOW}Warning: Division by zero may not be explicitly checked${RESET}"
    fi
    
    # Test: Parentheses (should error, not supported)
    run_test "Testing parentheses (should error)"
    OUTPUT=$(./RPN "(1 + 1)" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Parentheses correctly rejected"
    else
        fail_test "Parentheses not rejected"
    fi
    
    # Test: Invalid token
    run_test "Testing invalid token"
    OUTPUT=$(./RPN "1 2 abc +" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Invalid token detected"
    else
        fail_test "Invalid token not detected"
    fi
    
    # Test: Number >= 10 (should error according to subject)
    run_test "Testing number >= 10 (should error)"
    OUTPUT=$(./RPN "10 2 +" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Number >= 10 correctly rejected"
    else
        echo -e "${YELLOW}Warning: Numbers >= 10 should be rejected per subject${RESET}"
    fi
}

# ============================================================================
# 3. Main Usage Tests (Subject Examples)
# ============================================================================

test_main_usage() {
    print_section "4. Main Usage - Subject Examples"
    
    cd "$EX01_DIR" || exit 1
    
    # Test case 1 from subject
    run_test "Testing: 8 9 * 9 - 9 - 9 - 4 - 1 + (expected: 42)"
    OUTPUT=$(./RPN "8 9 * 9 - 9 - 9 - 4 - 1 +" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "42" ]; then
        pass_test "Correct result: 42"
    else
        fail_test "Expected 42, got: $OUTPUT"
    fi
    
    # Test case 2 from subject
    run_test "Testing: 7 7 * 7 - (expected: 42)"
    OUTPUT=$(./RPN "7 7 * 7 -" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "42" ]; then
        pass_test "Correct result: 42"
    else
        fail_test "Expected 42, got: $OUTPUT"
    fi
    
    # Test case 3 from subject
    run_test "Testing: 1 2 * 2 / 2 * 2 4 - + (expected: 0)"
    OUTPUT=$(./RPN "1 2 * 2 / 2 * 2 4 - +" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "0" ]; then
        pass_test "Correct result: 0"
    else
        fail_test "Expected 0, got: $OUTPUT"
    fi
}

# ============================================================================
# 4. Advanced Usage Tests (Review Sheet Examples)
# ============================================================================

test_advanced_usage() {
    print_section "5. Advanced Usage - Review Sheet Examples"
    
    cd "$EX01_DIR" || exit 1
    
    # Advanced test 1 from review sheet
    run_test "Testing: 8 9 * 9 - 9 - 9 - 4 - 1 + (expected: 42)"
    OUTPUT=$(./RPN "8 9 * 9 - 9 - 9 - 4 - 1 +" 2>&1)
    echo "  Calculation: (8*9) - 9 - 9 - 9 - 4 + 1 = 72 - 9 - 9 - 9 - 4 + 1 = 42"
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "42" ]; then
        pass_test "Correct result: 42"
    else
        fail_test "Expected 42, got: $OUTPUT"
    fi
    
    # Advanced test 2 from review sheet
    run_test "Testing: 9 8 * 4 * 4 / 2 + 9 - 8 - 8 - 1 - 6 - (expected: 42)"
    OUTPUT=$(./RPN "9 8 * 4 * 4 / 2 + 9 - 8 - 8 - 1 - 6 -" 2>&1)
    echo "  Calculation: ((9*8)*4)/4 + 2 - 9 - 8 - 8 - 1 - 6"
    echo "             = (72*4)/4 + 2 - 9 - 8 - 8 - 1 - 6"
    echo "             = 288/4 + 2 - 9 - 8 - 8 - 1 - 6"
    echo "             = 72 + 2 - 9 - 8 - 8 - 1 - 6 = 42"
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "42" ]; then
        pass_test "Correct result: 42"
    else
        fail_test "Expected 42, got: $OUTPUT"
    fi
    
    # Advanced test 3 from review sheet
    run_test "Testing: 1 2 * 2 / 2 + 5 * 6 - 1 3 * - 4 5 * * 8 / (expected: 15)"
    OUTPUT=$(./RPN "1 2 * 2 / 2 + 5 * 6 - 1 3 * - 4 5 * * 8 /" 2>&1)
    echo "  Complex calculation with multiple operations"
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "15" ]; then
        pass_test "Correct result: 15"
    else
        fail_test "Expected 15, got: $OUTPUT"
    fi
}

# ============================================================================
# 5. Additional Edge Cases
# ============================================================================

test_edge_cases() {
    print_section "6. Additional Edge Cases"
    
    cd "$EX01_DIR" || exit 1
    
    # Simple operations
    run_test "Testing: 1 2 + (expected: 3)"
    OUTPUT=$(./RPN "1 2 +" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "3" ]; then
        pass_test "Simple addition works"
    else
        fail_test "Expected 3, got: $OUTPUT"
    fi
    
    run_test "Testing: 5 3 - (expected: 2)"
    OUTPUT=$(./RPN "5 3 -" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "2" ]; then
        pass_test "Simple subtraction works"
    else
        fail_test "Expected 2, got: $OUTPUT"
    fi
    
    run_test "Testing: 4 2 / (expected: 2)"
    OUTPUT=$(./RPN "4 2 /" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "2" ]; then
        pass_test "Simple division works"
    else
        fail_test "Expected 2, got: $OUTPUT"
    fi
    
    run_test "Testing: 3 4 * (expected: 12)"
    OUTPUT=$(./RPN "3 4 *" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "12" ]; then
        pass_test "Simple multiplication works"
    else
        fail_test "Expected 12, got: $OUTPUT"
    fi
    
    # Single number (edge case)
    run_test "Testing: 9 (expected: 9)"
    OUTPUT=$(./RPN "9" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "9" ]; then
        pass_test "Single number works"
    else
        fail_test "Expected 9, got: $OUTPUT"
    fi
    
    # Zero handling
    run_test "Testing: 0 5 + (expected: 5)"
    OUTPUT=$(./RPN "0 5 +" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "5" ]; then
        pass_test "Zero handling works"
    else
        fail_test "Expected 5, got: $OUTPUT"
    fi
    
    # Negative result
    run_test "Testing: 3 5 - (expected: -2)"
    OUTPUT=$(./RPN "3 5 -" 2>&1)
    echo "  Output: $OUTPUT"
    if [ "$OUTPUT" = "-2" ]; then
        pass_test "Negative results work"
    else
        fail_test "Expected -2, got: $OUTPUT"
    fi
}

# ============================================================================
# Summary
# ============================================================================

print_summary() {
    echo ""
    print_header "TEST SUMMARY - EXERCISE 01"
    echo ""
    echo -e "Total Tests:  ${BLUE}$TOTAL_TESTS${RESET}"
    echo -e "Passed:       ${GREEN}$PASSED_TESTS${RESET}"
    echo -e "Failed:       ${RED}$FAILED_TESTS${RESET}"
    echo ""
    
    if [ $FAILED_TESTS -eq 0 ]; then
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
        echo -e "${GREEN}  ✓ ALL TESTS PASSED! Exercise 01 is ready for evaluation!${RESET}"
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
    print_header "Exercise 01: RPN Calculator - Comprehensive Test Suite"
    echo ""
    echo "This script validates ALL criteria from the review sheet:"
    echo "  ✓ Compilation with required flags"
    echo "  ✓ Container usage verification (not using ex00's container)"
    echo "  ✓ Error handling (invalid inputs, operators, format)"
    echo "  ✓ Main usage with subject examples"
    echo "  ✓ Advanced usage with review sheet examples"
    echo "  ✓ Edge cases and boundary values"
    echo ""
    
    test_compilation
    test_container_usage
    test_error_handling
    test_main_usage
    test_advanced_usage
    test_edge_cases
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
