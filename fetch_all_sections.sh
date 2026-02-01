#!/bin/bash

# Configuration
BASE_URL="https://www.mql5.com"
TARGET_DIR="/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/.claude/skills/mql5/references"
cd "$TARGET_DIR" || exit 1

# Array of sections to fetch (name, url, filename)
declare -a sections=(
    "Array Functions|/en/docs/array|array_functions.md"
    "Matrix and Vector Methods|/en/docs/matrix|matrix_and_vector_methods.md"
    "Account Information|/en/docs/account|account_information.md"
    "Checkup|/en/docs/check|checkup.md"
    "Event Handling|/en/docs/event_handlers|event_handling.md"
    "Market Info|/en/docs/marketinformation|market_info.md"
    "Economic Calendar|/en/docs/calendar|economic_calendar.md"
    "Timeseries and Indicators Access|/en/docs/series|timeseries_and_indicators_access.md"
    "Custom Symbols|/en/docs/customsymbols|custom_symbols.md"
    "Trade Signals|/en/docs/signals|trade_signals.md"
    "Network Functions|/en/docs/network|network_functions.md"
    "Global Variables of the Terminal|/en/docs/globals|global_variables_of_the_terminal.md"
    "File Functions|/en/docs/files|file_functions.md"
    "Custom Indicators|/en/docs/customind|custom_indicators.md"
    "Object Functions|/en/docs/objects|object_functions.md"
    "Technical Indicators|/en/docs/indicators|technical_indicators.md"
    "Working with Optimization Results|/en/docs/optimization_frames|working_with_optimization_results.md"
    "Working with Events|/en/docs/eventfunctions|working_with_events.md"
    "Working with OpenCL|/en/docs/opencl|working_with_opencl.md"
    "Working with databases|/en/docs/database|working_with_databases.md"
    "Working with DirectX|/en/docs/directx|working_with_directx.md"
    "Python Integration|/en/docs/python_metatrader5|python_integration.md"
    "ONNX models|/en/docs/onnx|onnx_models.md"
    "Standard Library|/en/docs/standardlibrary|standard_library.md"
    "Moving from MQL4|/en/docs/migration|moving_from_mql4.md"
    "List of MQL5 Functions|/en/docs/function_indices|list_of_mql5_functions.md"
    "List of MQL5 Constants|/en/docs/constant_indices|list_of_mql5_constants.md"
)

echo "Starting fetch of ${#sections[@]} sections..."
echo ""

count=0
for section in "${sections[@]}"; do
    IFS='|' read -r name url filename <<< "$section"
    count=$((count + 1))
    
    echo "[$count/${#sections[@]}] Fetching: $name"
    
    # Fetch the page content
    full_url="${BASE_URL}${url}"
    
    # Use curl to fetch and extract main content
    curl -s -L "$full_url" \
        -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
        -H "User-Agent: Mozilla/5.0" | \
        grep -o '<main[^>]*>.*</main>' | \
        sed 's/<[^>]*>//g' | \
        sed 's/&lt;/</g' | sed 's/&gt;/>/g' | sed 's/&amp;/\&/g' > "${filename}.tmp" 2>/dev/null
    
    if [ -s "${filename}.tmp" ]; then
        mv "${filename}.tmp" "$filename"
        echo "  ✓ Created $filename"
    else
        echo "  ✗ Failed to fetch $name"
        rm -f "${filename}.tmp"
    fi
    
    # Be nice to the server
    sleep 0.5
done

echo ""
echo "Fetch complete!"
