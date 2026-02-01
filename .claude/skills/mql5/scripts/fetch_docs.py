#!/usr/bin/env python3
"""
Fetch MQL5 documentation from https://www.mql5.com/en/docs
and create markdown files in the references directory.
"""

import json
import os
import sys
import time
from pathlib import Path
from datetime import datetime

# Add parent directory to path to import from mcp__web_reader
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '../../..'))

try:
    from mcp__web_reader.webReader import webReader
except ImportError:
    print("Error: Could not import webReader. Make sure the MCP server is available.")
    sys.exit(1)


def load_structure():
    """Load the documentation structure from JSON file."""
    script_dir = Path(__file__).parent.parent.parent.parent
    json_path = script_dir / "mql5_docs_structure.json"

    with open(json_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    return data['documentation']['sections']


def sanitize_filename(name):
    """Convert section name to safe filename."""
    # Convert to lowercase, replace spaces with underscores
    filename = name.lower().replace(' ', '_')
    # Remove special characters
    filename = ''.join(c for c in filename if c.isalnum() or c in '_-')
    return filename + '.md'


def create_markdown_content(section, content):
    """Create formatted markdown content from fetched data."""
    md_content = f"""# {section['name']}

**URL**: {section['url']}
**Last Updated**: {datetime.now().strftime('%Y-%m-%d')}

## Overview
{section.get('description', 'No description available.')}

## Documentation Content
{content}

## Subsections
"""

    if 'subsections' in section:
        for subsection in section['subsections']:
            md_content += f"- [{subsection['name']}]({subsection['url']})\n"

    md_content += f"""
## See Also
- [MQL5 Documentation]({section['url']})
"""

    return md_content


def fetch_section(section, refs_dir, missing_sections):
    """Fetch a single documentation section."""
    filename = sanitize_filename(section['name'])
    filepath = refs_dir / filename

    try:
        print(f"Fetching: {section['name']}...")

        # Fetch content using webReader
        result = webReader(
            url=section['url'],
            return_format="markdown"
        )

        if result and len(result) > 0:
            # Extract content from webReader result
            content = result[0].get('text', {}).get('content', '')

            if not content:
                content = result[0].get('text', {}).get('description', '')

            # Create markdown content
            md_content = create_markdown_content(section, content)

            # Write to file
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(md_content)

            print(f"  ✓ Created: {filename}")
            return True
        else:
            print(f"  ✗ No content returned: {section['name']}")
            missing_sections.append(section)
            return False

    except Exception as e:
        print(f"  ✗ Error fetching {section['name']}: {str(e)}")
        missing_sections.append(section)
        return False


def create_index(sections, refs_dir):
    """Create INDEX.md with all sections."""
    index_content = """# MQL5 Documentation Index

Complete index of all MQL5 documentation sections available locally.

**Last Updated**: {}
**Total Sections**: {}

---

## Documentation Sections

""".format(datetime.now().strftime('%Y-%m-%d'), len(sections))

    # Group sections by category
    categories = {
        'Language Fundamentals': [],
        'Data & Types': [],
        'Trading Functions': [],
        'Market Data': [],
        'File & Network': [],
        'Graphics & UI': [],
        'Advanced Features': [],
        'Standard Library': [],
        'Reference': []
    }

    # Categorize sections
    for section in sections:
        name = section['name']
        filename = sanitize_filename(name)

        if name in ['Language Basics', 'Predefined Variables', 'Constants, Enumerations and Structures']:
            categories['Language Fundamentals'].append((name, filename, section.get('description', '')))
        elif name in ['Array Functions', 'Matrix and Vector Methods', 'Conversion Functions', 'Math Functions', 'String Functions', 'Date and Time']:
            categories['Data & Types'].append((name, filename, section.get('description', '')))
        elif name in ['Trade Functions', 'Account Information', 'Trade Signals', 'Order Functions', 'Position Functions', 'History Functions']:
            categories['Trading Functions'].append((name, filename, section.get('description', '')))
        elif name in ['Market Info', 'Timeseries and Indicators Access', 'Custom Symbols', 'Economic Calendar']:
            categories['Market Data'].append((name, filename, section.get('description', '')))
        elif name in ['File Functions', 'Network Functions', 'Global Variables of the Terminal']:
            categories['File & Network'].append((name, filename, section.get('description', '')))
        elif name in ['Chart Operations', 'Object Functions', 'Custom Indicators', 'Technical Indicators']:
            categories['Graphics & UI'].append((name, filename, section.get('description', '')))
        elif name in ['Working with Optimization Results', 'Working with Events', 'Working with OpenCL', 'Working with databases', 'Working with DirectX', 'Python Integration', 'ONNX models']:
            categories['Advanced Features'].append((name, filename, section.get('description', '')))
        elif name == 'Standard Library':
            categories['Standard Library'].append((name, filename, section.get('description', '')))
        else:
            categories['Reference'].append((name, filename, section.get('description', '')))

    # Generate index content
    for category, items in categories.items():
        if items:
            index_content += f"### {category}\n\n"
            for name, filename, description in items:
                index_content += f"- [{name}]({filename}) - {description}\n"
            index_content += "\n"

    index_content += """
---

## Online Resources

- [MQL5 Official Documentation](https://www.mql5.com/en/docs)
- [MQL5 Community Forum](https://www.mql5.com/en/forum)
- [MQL5 CodeBase](https://www.mql5.com/en/code)
- [MQL5 Articles](https://www.mql5.com/en/articles)

---

*This documentation was fetched from https://www.mql5.com/en/docs*
"""

    # Write index
    index_path = refs_dir / 'INDEX.md'
    with open(index_path, 'w', encoding='utf-8') as f:
        f.write(index_content)

    print(f"\n✓ Created INDEX.md")


def main():
    """Main function to fetch all documentation."""
    print("MQL5 Documentation Fetcher")
    print("=" * 50)

    # Load structure
    print("\nLoading documentation structure...")
    sections = load_structure()
    print(f"Found {len(sections)} main sections")

    # Setup directories
    script_dir = Path(__file__).parent.parent.parent.parent
    refs_dir = script_dir / '.claude' / 'skills' / 'mql5' / 'references'
    refs_dir.mkdir(parents=True, exist_ok=True)

    print(f"Output directory: {refs_dir}")

    # Fetch all sections
    print("\nFetching documentation sections...")
    missing_sections = []
    success_count = 0

    for i, section in enumerate(sections, 1):
        print(f"\n[{i}/{len(sections)}] ", end="")

        if fetch_section(section, refs_dir, missing_sections):
            success_count += 1

        # Rate limiting - be polite to the server
        time.sleep(0.5)

    # Create index
    print("\n" + "=" * 50)
    create_index(sections, refs_dir)

    # Create missing sections log if any
    if missing_sections:
        missing_path = refs_dir / 'MISSING.md'
        with open(missing_path, 'w', encoding='utf-8') as f:
            f.write("# Missing Documentation Sections\n\n")
            f.write(f"The following sections could not be fetched:\n\n")
            for section in missing_sections:
                f.write(f"- [{section['name']}]({section['url']})\n")
        print(f"⚠ Created MISSING.md with {len(missing_sections)} unfetchable sections")

    # Summary
    print("\n" + "=" * 50)
    print("Fetch Complete!")
    print(f"  Successfully fetched: {success_count}/{len(sections)}")
    print(f"  Failed: {len(missing_sections)}/{len(sections)}")
    print(f"  Output directory: {refs_dir}")
    print("=" * 50)


if __name__ == '__main__':
    main()
