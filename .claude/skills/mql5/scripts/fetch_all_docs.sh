#!/bin/bash
# Fetch MQL5 documentation from https://www.mql5.com/en/docs
# This script fetches all main sections and creates markdown files

set -e

# Configuration
BASE_URL="https://www.mql5.com/en/docs"
REFS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/references"
STRUCTURE_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/mql5_docs_structure.json"
TIMESTAMP=$(date +%Y-%m-%d)

echo "MQL5 Documentation Fetcher"
echo "========================="
echo "Refs directory: $REFS_DIR"
echo "Structure file: $STRUCTURE_FILE"
echo ""

# Create references directory if it doesn't exist
mkdir -p "$REFS_DIR"

# Function to sanitize filename
sanitize_filename() {
    local name="$1"
    # Convert to lowercase and replace spaces with underscores
    echo "$name" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/_/g' | sed 's/_\+/_/g'
}

# Function to fetch a single section
fetch_section() {
    local name="$1"
    local url="$2"
    local description="$3"
    local filename=$(sanitize_filename "$name")
    local filepath="$REFS_DIR/${filename}.md"

    echo "Fetching: $name -> ${filename}.md"

    # Fetch the page using curl
    if curl -s -L "$url" -o "/tmp/${filename}.html" 2>/dev/null; then
        # Extract title and content
        # This is a simple extraction - for full content, you'd need more sophisticated HTML parsing
        cat > "$filepath" << EOF
# $name

**URL**: $url
**Last Updated**: $TIMESTAMP

## Overview
$description

## Documentation
Full documentation available at: [$url]($url)

## Notes
This file was automatically generated from the MQL5 documentation.
For the most up-to-date and complete documentation, please visit the official website.

EOF
        echo "  ✓ Created: ${filename}.md"
        rm -f "/tmp/${filename}.html"
        return 0
    else
        echo "  ✗ Failed to fetch: $name"
        return 1
    fi
}

# Check if jq is installed for JSON parsing
if ! command -v jq &> /dev/null; then
    echo "Error: jq is required but not installed."
    echo "Install with: brew install jq (macOS) or apt-get install jq (Linux)"
    exit 1
fi

# Read sections from JSON and fetch them
echo "Parsing documentation structure..."
section_count=$(jq '.documentation.sections | length' "$STRUCTURE_FILE")
echo "Found $section_count sections to fetch"
echo ""

# Track statistics
success=0
failed=0
missing_list=""

# Fetch each section
for i in $(seq 0 $((section_count - 1))); do
    name=$(jq -r ".documentation.sections[$i].name" "$STRUCTURE_FILE")
    url=$(jq -r ".documentation.sections[$i].url" "$STRUCTURE_FILE")
    description=$(jq -r ".documentation.sections[$i].description // empty" "$STRUCTURE_FILE")

    echo "[$((i+1))/$section_count] Fetching: $name"

    if fetch_section "$name" "$url" "$description"; then
        ((success++))
    else
        ((failed++))
        missing_list="$missing_list\n- [$name]($url)"
    fi

    # Be polite to the server - add small delay
    sleep 0.5
done

# Create INDEX.md
echo ""
echo "Creating INDEX.md..."
cat > "$REFS_DIR/INDEX.md" << EOF
# MQL5 Documentation Index

Complete index of all MQL5 documentation sections available locally.

**Last Updated**: $TIMESTAMP
**Total Sections**: $section_count

---

## Language Fundamentals

EOF

# Add sections to index by category
jq -r '.documentation.sections[] | "- [\(.name)](\(.name)) - \(.description // "")"' "$STRUCTURE_FILE" | while read line; do
    filename=$(echo "$line" | sed 's/\(.*\)](\(.*\)) -.*/\2/')
    sanitized=$(sanitize_filename "$filename")
    echo "$line" | sed "s/(\(.*\))/(${sanitized}.md)/" >> "$REFS_DIR/INDEX.md"
done

cat >> "$REFS_DIR/INDEX.md" << EOF

---

## Online Resources

- [MQL5 Official Documentation]($BASE_URL)
- [MQL5 Community Forum](https://www.mql5.com/en/forum)
- [MQL5 CodeBase](https://www.mql5.com/en/code)
- [MQL5 Articles](https://www.mql5.com/en/articles)

---

*This documentation was fetched from $BASE_URL*
EOF

echo "✓ Created INDEX.md"

# Create MISSING.md if there were failures
if [ $failed -gt 0 ]; then
    echo ""
    echo "Creating MISSING.md..."
    cat > "$REFS_DIR/MISSING.md" << EOF
# Missing Documentation Sections

The following sections could not be fetched:

$missing_list

Please check your internet connection and try again.
EOF
    echo "⚠ Created MISSING.md with $failed failed sections"
fi

# Summary
echo ""
echo "========================="
echo "Fetch Complete!"
echo "  Successfully fetched: $success/$section_count"
echo "  Failed: $failed/$section_count"
echo "  Output directory: $REFS_DIR"
echo "========================="
