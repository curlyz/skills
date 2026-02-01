#!/usr/bin/env python3
"""
Script to list all 37 MQL5 documentation sections.
"""

import json

# Load the documentation structure
with open('/Users/dm-hoang-duc-trung.nguyen/Documents/anatalab/mql5/mql5_docs_structure.json', 'r') as f:
    data = json.load(f)

sections = data['documentation']['sections']

def kebab_case(name):
    """Convert section name to kebab-case filename."""
    return name.lower().replace(',', '').replace(' ', '_').replace('/', '_')

print(f"Total sections to fetch: {len(sections)}\n")
print("All sections:")
for idx, section in enumerate(sections, 1):
    name = section['name']
    url = section['url']
    description = section.get('description', '')
    subsections = section.get('subsections', [])
    filename = f"{kebab_case(name)}.md"
    
    print(f"{idx}. {name}")
    print(f"   URL: {url}")
    print(f"   File: {filename}")
    print(f"   Subsections: {len(subsections)}")
    print()
