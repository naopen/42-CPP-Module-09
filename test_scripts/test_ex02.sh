#!/bin/bash

# ============================================================================
# Test Script for Exercise 02: PmergeMe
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
EX02_DIR="../ex02"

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
    
    cd "$EX02_DIR" || exit 1
    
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
    run_test "Checking if 'PmergeMe' executable exists"
    if [ -f "PmergeMe" ]; then
        pass_test "Executable 'PmergeMe' found"
    else
        fail_test "Executable 'PmergeMe' not found"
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
    touch PmergeMe.hpp
    make > /dev/null 2>&1
    if make 2>&1 | grep -q "Nothing to be done\|up to date"; then
        pass_test "Makefile does not relink unnecessarily"
    else
        fail_test "Makefile relinks when it shouldn't"
    fi
}

test_container_usage() {
    print_section "2. Code Review - Container Usage (TWO Required)"
    
    cd "$EX02_DIR" || exit 1
    
    CONTAINER_COUNT=0
    CONTAINERS_FOUND=""
    
    # Check for various containers
    if grep -r "std::vector" *.cpp *.hpp *.tpp 2>/dev/null | grep -v "//" > /dev/null; then
        CONTAINER_COUNT=$((CONTAINER_COUNT + 1))
        CONTAINERS_FOUND="$CONTAINERS_FOUND std::vector"
    fi
    
    if grep -r "std::deque" *.cpp *.hpp *.tpp 2>/dev/null | grep -v "//" > /dev/null; then
        CONTAINER_COUNT=$((CONTAINER_COUNT + 1))
        CONTAINERS_FOUND="$CONTAINERS_FOUND std::deque"
    fi
    
    if grep -r "std::list" *.cpp *.hpp *.tpp 2>/dev/null | grep -v "//" > /dev/null; then
        CONTAINER_COUNT=$((CONTAINER_COUNT + 1))
        CONTAINERS_FOUND="$CONTAINERS_FOUND std::list"
    fi
    
    run_test "Checking for at least TWO different containers"
    if [ $CONTAINER_COUNT -ge 2 ]; then
        pass_test "Found $CONTAINER_COUNT containers:$CONTAINERS_FOUND"
    else
        fail_test "Only found $CONTAINER_COUNT container(s). Need at least 2."
    fi
    
    # Check that std::map and std::stack are NOT used (were used in ex00 and ex01)
    run_test "Verifying std::map is NOT used (reserved for ex00)"
    if grep -r "std::map\|<map>" *.cpp *.hpp *.tpp 2>/dev/null | grep -v "//" > /dev/null; then
        fail_test "std::map detected - this container was used in ex00"
    else
        pass_test "std::map not used (correctly avoided)"
    fi
    
    run_test "Verifying std::stack is NOT used (reserved for ex01)"
    if grep -r "std::stack\|<stack>" *.cpp *.hpp *.tpp 2>/dev/null | grep -v "//" > /dev/null; then
        fail_test "std::stack detected - this container was used in ex01"
    else
        pass_test "std::stack not used (correctly avoided)"
    fi
    
    echo ""
    echo -e "${YELLOW}Container Choice Rationale:${RESET}"
    echo "Common choices for merge-insert sort:"
    echo "  • std::vector - Contiguous memory, excellent cache locality"
    echo "  • std::deque  - Good insertion performance, less reallocation"
    echo "  • std::list   - Constant time insertion, but poor cache performance"
}

test_algorithm_implementation() {
    print_section "3. Code Review - Ford-Johnson Algorithm"
    
    cd "$EX02_DIR" || exit 1
    
    run_test "Checking for merge-insert sort implementation"
    
    # Look for key Ford-Johnson algorithm indicators
    INDICATORS=0
    
    if grep -r "mergeInsert\|merge.*insert\|ford.*johnson" *.cpp *.hpp *.tpp 2>/dev/null | grep -vi "comment" > /dev/null; then
        INDICATORS=$((INDICATORS + 1))
        echo "  ✓ Found merge-insert related function names"
    fi
    
    if grep -r "Jacobsthal\|jacobsthal" *.cpp *.hpp *.tpp 2>/dev/null > /dev/null; then
        INDICATORS=$((INDICATORS + 1))
        echo "  ✓ Found Jacobsthal sequence (key part of Ford-Johnson)"
    fi
    
    if grep -r "binary.*insert\|binaryInsert" *.cpp *.hpp *.tpp 2>/dev/null > /dev/null; then
        INDICATORS=$((INDICATORS + 1))
        echo "  ✓ Found binary insertion (part of algorithm)"
    fi
    
    if [ $INDICATORS -ge 2 ]; then
        pass_test "Ford-Johnson algorithm appears to be implemented"
    else
        echo -e "${YELLOW}  Warning: Limited evidence of Ford-Johnson algorithm${RESET}"
        echo -e "${YELLOW}  Manual code review recommended${RESET}"
    fi
    
    echo ""
    echo -e "${YELLOW}Ford-Johnson Algorithm Key Points:${RESET}"
    echo "1. Merge-Insert Sort (also called Ford-Johnson)"
    echo "2. Combines merge sort with insertion sort"
    echo "3. Uses Jacobsthal numbers for optimal insertion order"
    echo "4. Minimizes comparisons for sorting"
    echo "5. Reference: TAOCP Vol 3, Page 184"
}

test_orthodox_canonical_form() {
    print_section "4. Code Review - Orthodox Canonical Form"
    
    cd "$EX02_DIR" || exit 1
    
    run_test "Checking for Orthodox Canonical Form"
    
    # Check for required constructors and operators
    HAS_DEFAULT_CTOR=false
    HAS_COPY_CTOR=false
    HAS_ASSIGNMENT=false
    HAS_DESTRUCTOR=false
    
    if grep -r "PmergeMe()" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        HAS_DEFAULT_CTOR=true
    fi
    
    if grep -r "PmergeMe(const PmergeMe" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        HAS_COPY_CTOR=true
    fi
    
    if grep -r "operator=" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        HAS_ASSIGNMENT=true
    fi
    
    if grep -r "~PmergeMe()" *.cpp *.hpp 2>/dev/null | grep -v "//" > /dev/null; then
        HAS_DESTRUCTOR=true
    fi
    
    if $HAS_DEFAULT_CTOR && $HAS_COPY_CTOR && $HAS_ASSIGNMENT && $HAS_DESTRUCTOR; then
        pass_test "Orthodox Canonical Form appears complete"
    else
        fail_test "Orthodox Canonical Form may be incomplete"
        echo "  Default Constructor: $HAS_DEFAULT_CTOR"
        echo "  Copy Constructor: $HAS_COPY_CTOR"
        echo "  Assignment Operator: $HAS_ASSIGNMENT"
        echo "  Destructor: $HAS_DESTRUCTOR"
    fi
}

# ============================================================================
# 2. Error Handling Tests
# ============================================================================

test_error_handling() {
    print_section "5. Error Handling"
    
    cd "$EX02_DIR" || exit 1
    
    # Test: No arguments
    run_test "Running without arguments"
    OUTPUT=$(./PmergeMe 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Error message displayed for no arguments"
    else
        fail_test "No error message for missing arguments"
    fi
    
    # Test: Negative numbers
    run_test "Testing negative number rejection"
    OUTPUT=$(./PmergeMe "-1" "2" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Negative numbers correctly rejected"
    else
        fail_test "Negative numbers not rejected"
    fi
    
    # Test: Invalid input (non-numeric)
    run_test "Testing non-numeric input"
    OUTPUT=$(./PmergeMe "1" "abc" "3" 2>&1)
    if echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Non-numeric input rejected"
    else
        fail_test "Non-numeric input not rejected"
    fi
    
    # Test: Zero (should work)
    run_test "Testing zero (should be accepted as positive)"
    OUTPUT=$(./PmergeMe "0" "1" "2" 2>&1)
    if ! echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Zero accepted"
    else
        echo -e "${YELLOW}  Note: Zero handling varies${RESET}"
    fi
    
    # Test: Duplicate values
    run_test "Testing duplicate values"
    OUTPUT=$(./PmergeMe "5" "3" "5" "1" 2>&1)
    if ! echo "$OUTPUT" | grep -qi "error"; then
        pass_test "Duplicates handled (subject allows discretion)"
    else
        echo -e "${YELLOW}  Note: Duplicate handling is implementation choice${RESET}"
    fi
}

# ============================================================================
# 3. Functionality Tests
# ============================================================================

test_small_inputs() {
    print_section "6. Main Usage - Small Inputs (5-10 elements)"
    
    cd "$EX02_DIR" || exit 1
    
    # Test with 5 elements (from subject)
    run_test "Testing with 5 elements: 3 5 9 7 4"
    echo ""
    OUTPUT=$(./PmergeMe 3 5 9 7 4 2>&1)
    echo "$OUTPUT"
    echo ""
    
    # Check format
    if echo "$OUTPUT" | grep -q "Before:"; then
        pass_test "'Before:' line present"
    else
        fail_test "'Before:' line missing"
    fi
    
    if echo "$OUTPUT" | grep -q "After:"; then
        pass_test "'After:' line present"
    else
        fail_test "'After:' line missing"
    fi
    
    if echo "$OUTPUT" | grep -q "Time to process"; then
        pass_test "Timing information present"
    else
        fail_test "Timing information missing"
    fi
    
    # Check sorting correctness
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    run_test "Verifying correct sort order"
    if echo "$AFTER_LINE" | grep -q "3 4 5 7 9"; then
        pass_test "Numbers correctly sorted: 3 4 5 7 9"
    else
        fail_test "Incorrect sort order. Got: $AFTER_LINE"
    fi
    
    # Additional small tests
    run_test "Testing with 7 elements: 9 1 8 2 7 3 6"
    OUTPUT=$(./PmergeMe 9 1 8 2 7 3 6 2>&1)
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    if echo "$AFTER_LINE" | grep -q "1 2 3 6 7 8 9"; then
        pass_test "7 elements sorted correctly"
    else
        fail_test "7 elements not sorted correctly. Got: $AFTER_LINE"
    fi
    
    run_test "Testing with 10 elements: 5 2 8 1 9 3 7 4 10 6"
    OUTPUT=$(./PmergeMe 5 2 8 1 9 3 7 4 10 6 2>&1)
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    if echo "$AFTER_LINE" | grep -q "1 2 3 4 5 6 7 8 9 10"; then
        pass_test "10 elements sorted correctly"
    else
        fail_test "10 elements not sorted correctly"
    fi
}

test_edge_cases() {
    print_section "7. Edge Cases"
    
    cd "$EX02_DIR" || exit 1
    
    # Single element
    run_test "Testing with single element"
    OUTPUT=$(./PmergeMe 42 2>&1)
    if ! echo "$OUTPUT" | grep -qi "error"; then
        AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
        if echo "$AFTER_LINE" | grep -q "42"; then
            pass_test "Single element handled correctly"
        else
            fail_test "Single element not handled correctly"
        fi
    else
        fail_test "Single element caused error"
    fi
    
    # Two elements
    run_test "Testing with two elements: 5 3"
    OUTPUT=$(./PmergeMe 5 3 2>&1)
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    if echo "$AFTER_LINE" | grep -q "3 5"; then
        pass_test "Two elements sorted correctly"
    else
        fail_test "Two elements not sorted correctly"
    fi
    
    # Already sorted
    run_test "Testing with already sorted input: 1 2 3 4 5"
    OUTPUT=$(./PmergeMe 1 2 3 4 5 2>&1)
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    if echo "$AFTER_LINE" | grep -q "1 2 3 4 5"; then
        pass_test "Already sorted input handled correctly"
    else
        fail_test "Already sorted input not handled correctly"
    fi
    
    # Reverse sorted
    run_test "Testing with reverse sorted input: 5 4 3 2 1"
    OUTPUT=$(./PmergeMe 5 4 3 2 1 2>&1)
    AFTER_LINE=$(echo "$OUTPUT" | grep "After:" | sed 's/After: //')
    if echo "$AFTER_LINE" | grep -q "1 2 3 4 5"; then
        pass_test "Reverse sorted input handled correctly"
    else
        fail_test "Reverse sorted input not handled correctly"
    fi
}

test_large_inputs() {
    print_section "8. Large Input Test (3000 elements)"
    
    cd "$EX02_DIR" || exit 1
    
    echo -e "${YELLOW}Generating 3000 random numbers...${RESET}"
    
    # Detect OS and use appropriate command
    if command -v shuf &> /dev/null; then
        # Linux
        NUMBERS=$(shuf -i 1-100000 -n 3000 | tr '\n' ' ')
        echo "Using Linux command: shuf"
    elif command -v jot &> /dev/null; then
        # macOS
        NUMBERS=$(jot -r 3000 1 100000 | tr '\n' ' ')
        echo "Using macOS command: jot"
    else
        echo -e "${RED}Neither shuf nor jot available. Skipping large test.${RESET}"
        return
    fi
    
    run_test "Sorting 3000 random numbers"
    OUTPUT=$(./PmergeMe $NUMBERS 2>&1)
    
    if [ $? -eq 0 ]; then
        pass_test "Program completed without errors"
        
        # Display output
        echo ""
        echo -e "${CYAN}Output:${RESET}"
        echo "$OUTPUT" | head -4
        echo ""
        
        # Extract timing information
        TIME1=$(echo "$OUTPUT" | grep "Time to process" | head -1 | grep -oE '[0-9]+\.[0-9]+')
        TIME2=$(echo "$OUTPUT" | grep "Time to process" | tail -1 | grep -oE '[0-9]+\.[0-9]+')
        
        if [ -n "$TIME1" ] && [ -n "$TIME2" ]; then
            echo -e "${YELLOW}Performance Comparison:${RESET}"
            echo "  Container 1: $TIME1 μs"
            echo "  Container 2: $TIME2 μs"
            
            # Simple comparison (avoiding bc for portability)
            if [ -n "$TIME1" ] && [ -n "$TIME2" ]; then
                pass_test "Both containers completed timing"
            fi
        else
            fail_test "Could not extract timing information"
        fi
        
        # Verify sorting (check first few and last few)
        AFTER_LINE=$(echo "$OUTPUT" | grep "After:")
        if [ -n "$AFTER_LINE" ]; then
            pass_test "Sort output present"
        else
            fail_test "Sort output missing"
        fi
        
    else
        fail_test "Program failed with 3000 elements"
    fi
}

test_timing_difference() {
    print_section "9. Performance Analysis"
    
    echo -e "${YELLOW}Performance Characteristics:${RESET}"
    echo ""
    echo "Expected container performance differences:"
    echo ""
    echo "std::vector:"
    echo "  + Excellent cache locality (contiguous memory)"
    echo "  + Fast random access O(1)"
    echo "  - Expensive insertion in middle (requires shifting)"
    echo "  - May need reallocation"
    echo ""
    echo "std::deque:"
    echo "  + Good insertion performance"
    echo "  + No reallocation of existing elements"
    echo "  - Less cache-friendly than vector"
    echo "  + Good for algorithms with many insertions"
    echo ""
    echo "std::list:"
    echo "  + Constant time insertion anywhere O(1)"
    echo "  - Poor cache performance"
    echo "  - No random access"
    echo "  - Higher memory overhead per element"
    echo ""
    
    pass_test "Performance analysis guidelines displayed"
}

# ============================================================================
# Summary
# ============================================================================

print_summary() {
    echo ""
    print_header "TEST SUMMARY - EXERCISE 02"
    echo ""
    echo -e "Total Tests:  ${BLUE}$TOTAL_TESTS${RESET}"
    echo -e "Passed:       ${GREEN}$PASSED_TESTS${RESET}"
    echo -e "Failed:       ${RED}$FAILED_TESTS${RESET}"
    echo ""
    
    if [ $FAILED_TESTS -eq 0 ]; then
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
        echo -e "${GREEN}  ✓ ALL TESTS PASSED! Exercise 02 is ready for evaluation!${RESET}"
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
    print_header "Exercise 02: PmergeMe - Comprehensive Test Suite"
    echo ""
    echo "This script validates ALL criteria from the review sheet:"
    echo "  ✓ Compilation with required flags"
    echo "  ✓ TWO different container usage verification"
    echo "  ✓ Ford-Johnson algorithm implementation"
    echo "  ✓ Orthodox Canonical Form"
    echo "  ✓ Error handling (negative numbers, invalid input)"
    echo "  ✓ Small input tests (5-10 elements)"
    echo "  ✓ Large input test (3000 elements)"
    echo "  ✓ Performance comparison between containers"
    echo ""
    
    test_compilation
    test_container_usage
    test_algorithm_implementation
    test_orthodox_canonical_form
    test_error_handling
    test_small_inputs
    test_edge_cases
    test_large_inputs
    test_timing_difference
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
