#!/bin/bash

shopt -s nullglob

testbenches=(verification/*_tb.sv)

total=0
passed=0
failed=0

build_dir="regression_build"
mkdir -p "$build_dir"

echo "========================================"
echo "       RISC-V CPU REGRESSION TEST"
echo "========================================"
echo "Testbenches found: ${#testbenches[@]}"
echo

for tb in "${testbenches[@]}"; do

    total=$((total + 1))

    top=$(basename "$tb" .sv)
    executable="$build_dir/$top"
    log="$build_dir/$top.log"

    echo "[$total/${#testbenches[@]}] Testing: $top"

    if iverilog -g2012 -s "$top" -o "$executable" rtl/*.v "$tb" > "$log" 2>&1; then

        if vvp "$executable" >> "$log" 2>&1; then
            echo "  PASS"
            passed=$((passed + 1))
        else
            echo "  FAIL: Simulation error"
            failed=$((failed + 1))
            cat "$log"
        fi

    else
        echo "  FAIL: Compilation error"
        failed=$((failed + 1))
        cat "$log"
    fi

    echo
done

echo "========================================"
echo "           FINAL SUMMARY"
echo "========================================"
echo "Total testbenches : $total"
echo "Passed            : $passed"
echo "Failed            : $failed"
echo "========================================"

if [ "$failed" -eq 0 ] && [ "$total" -eq 32 ]; then
    echo "ALL 32 TESTBENCHES PASSED!"
else
    echo "REGRESSION NEEDS ATTENTION."
fi
