#!/bin/bash

# ============================================================================
# Master Test Script for C++ Module 09
# Runs all exercise tests and provides comprehensive results
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Test results
declare -A RESULTS
TOTAL_EXERCISES=3
PASSED_EXERCISES=0

# ============================================================================
# Helper Functions
# ============================================================================

print_banner() {
    echo -e "${CYAN}${BOLD}"
    echo "╔════════════════════════════════════════════════════════════════════════╗"
    echo "║                                                                        ║"
    echo "║                   C++ MODULE 09 - TEST SUITE                           ║"
    echo "║                                                                        ║"
    echo "║                Comprehensive Evaluation Checker                        ║"
    echo "║                                                                        ║"
    echo "╚════════════════════════════════════════════════════════════════════════╝"
    echo -e "${RESET}"
}

print_exercise_header() {
    echo ""
    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    echo -e "${MAGENTA}${BOLD}  $1${RESET}"
    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
}

run_exercise_test() {
    local exercise_num=$1
    local exercise_name=$2
    local test_script=$3
    
    print_exercise_header "Exercise $exercise_num: $exercise_name"
    
    if [ ! -f "$test_script" ]; then
        echo -e "${RED}✗ Test script not found: $test_script${RESET}"
        RESULTS[$exercise_num]="NOT_FOUND"
        return 1
    fi
    
    # Make script executable
    chmod +x "$test_script"
    
    # Run the test script
    if bash "$test_script"; then
        echo -e "${GREEN}${BOLD}✓ Exercise $exercise_num: ALL TESTS PASSED${RESET}"
        RESULTS[$exercise_num]="PASS"
        PASSED_EXERCISES=$((PASSED_EXERCISES + 1))
        return 0
    else
        echo -e "${RED}${BOLD}✗ Exercise $exercise_num: SOME TESTS FAILED${RESET}"
        RESULTS[$exercise_num]="FAIL"
        return 1
    fi
}

print_final_summary() {
    echo ""
    echo ""
    echo -e "${CYAN}${BOLD}╔════════════════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}${BOLD}║                         FINAL TEST SUMMARY                             ║${RESET}"
    echo -e "${CYAN}${BOLD}╚════════════════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    
    # Display individual results
    for ex in 00 01 02; do
        case $ex in
            00) name="Bitcoin Exchange" ;;
            01) name="RPN Calculator" ;;
            02) name="PmergeMe" ;;
        esac
        
        printf "  Exercise %s: %-25s " "$ex" "$name"
        
        if [ "${RESULTS[$ex]}" = "PASS" ]; then
            echo -e "${GREEN}${BOLD}✓ PASSED${RESET}"
        elif [ "${RESULTS[$ex]}" = "FAIL" ]; then
            echo -e "${RED}${BOLD}✗ FAILED${RESET}"
        else
            echo -e "${YELLOW}${BOLD}⚠ NOT TESTED${RESET}"
        fi
    done
    
    echo ""
    echo -e "  ${BOLD}Total:${RESET} $PASSED_EXERCISES / $TOTAL_EXERCISES exercises passed"
    echo ""
    
    # Final verdict
    if [ $PASSED_EXERCISES -eq $TOTAL_EXERCISES ]; then
        echo -e "${GREEN}${BOLD}╔════════════════════════════════════════════════════════════════════════╗${RESET}"
        echo -e "${GREEN}${BOLD}║                                                                        ║${RESET}"
        echo -e "${GREEN}${BOLD}║  🎉 SUCCESS! All exercises passed all tests!                           ║${RESET}"
        echo -e "${GREEN}${BOLD}║                                                                        ║${RESET}"
        echo -e "${GREEN}${BOLD}║  Your Module 09 is ready for peer evaluation!                         ║${RESET}"
        echo -e "${GREEN}${BOLD}║                                                                        ║${RESET}"
        echo -e "${GREEN}${BOLD}╚════════════════════════════════════════════════════════════════════════╝${RESET}"
        return 0
    else
        echo -e "${RED}${BOLD}╔════════════════════════════════════════════════════════════════════════╗${RESET}"
        echo -e "${RED}${BOLD}║                                                                        ║${RESET}"
        echo -e "${RED}${BOLD}║  ⚠️  WARNING: Some tests failed                                        ║${RESET}"
        echo -e "${RED}${BOLD}║                                                                        ║${RESET}"
        echo -e "${RED}${BOLD}║  Please review the failed tests above and fix the issues.             ║${RESET}"
        echo -e "${RED}${BOLD}║                                                                        ║${RESET}"
        echo -e "${RED}${BOLD}╚════════════════════════════════════════════════════════════════════════╝${RESET}"
        return 1
    fi
}

show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -a, --all       Run all exercise tests (default)"
    echo "  -0, --ex00      Run only Exercise 00 tests"
    echo "  -1, --ex01      Run only Exercise 01 tests"
    echo "  -2, --ex02      Run only Exercise 02 tests"
    echo "  -h, --help      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0              # Run all tests"
    echo "  $0 --ex00       # Run only Exercise 00"
    echo "  $0 -1           # Run only Exercise 01"
}

# ============================================================================
# Main Execution
# ============================================================================

main() {
    cd "$SCRIPT_DIR" || exit 1
    
    # Parse command line arguments
    RUN_EX00=false
    RUN_EX01=false
    RUN_EX02=false
    RUN_ALL=true
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -a|--all)
                RUN_ALL=true
                shift
                ;;
            -0|--ex00)
                RUN_EX00=true
                RUN_ALL=false
                shift
                ;;
            -1|--ex01)
                RUN_EX01=true
                RUN_ALL=false
                shift
                ;;
            -2|--ex02)
                RUN_EX02=true
                RUN_ALL=false
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Print banner
    print_banner
    
    echo -e "${BOLD}Test Configuration:${RESET}"
    echo "  Working directory: $SCRIPT_DIR"
    echo "  Date: $(date)"
    echo ""
    
    # Run tests based on options
    if $RUN_ALL || $RUN_EX00; then
        run_exercise_test "00" "Bitcoin Exchange" "$SCRIPT_DIR/test_ex00.sh"
    fi
    
    if $RUN_ALL || $RUN_EX01; then
        run_exercise_test "01" "RPN Calculator" "$SCRIPT_DIR/test_ex01.sh"
    fi
    
    if $RUN_ALL || $RUN_EX02; then
        run_exercise_test "02" "PmergeMe" "$SCRIPT_DIR/test_ex02.sh"
    fi
    
    # Print final summary
    print_final_summary
    
    # Return appropriate exit code
    if [ $PASSED_EXERCISES -eq $TOTAL_EXERCISES ]; then
        exit 0
    else
        exit 1
    fi
}

# Run main function
main "$@"
