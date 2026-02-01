---
name: mql5-fetch-docs
description: Fetches and bundles ALL MQL5 documentation from https://www.mql5.com/en/docs into .claude/skills/mql5. This includes all 37 major sections with their sub-sections, creating a complete offline reference.
argument-hint: [optional section name or 'all']
---

<objective>
Fetch and bundle the complete MQL5 documentation from the official website into the local skill directory for comprehensive offline reference.

This command will:
1. Read the MQL5 documentation structure from mql5_docs_structure.json
2. Fetch each documentation page using webReader
3. Create/update reference markdown files in .claude/skills/mql5/references/
4. Organize all content by sections for easy navigation
</objective>

<context>
The MQL5 skill directory exists at .claude/skills/mql5/ with:
- SKILL.md - Main skill file
- references/ - Directory for documentation sections (20 files already exist)
- assets/ - Templates and examples
- scripts/ - Utility scripts

A complete documentation structure JSON file exists at:
- mql5_docs_structure.json - Contains all 37 sections with URLs and descriptions

This task ensures EVERY section from https://www.mql5.com/en/docs is properly documented locally.
</context>

<requirements>
1. Read mql5_docs_structure.json to get the complete documentation structure
2. Fetch documentation for each section using webReader tool
3. Create/update markdown files in .claude/skills/mql5/references/ for each section
4. Organize content with clear structure:
   - Main sections as individual .md files
   - Include code examples from the documentation
   - Add function signatures and parameters
   - Include usage examples
5. Create an index file (references/INDEX.md) listing all available reference files
6. Update SKILL.md to reference all available documentation sections
7. Handle any fetch failures gracefully and log them
</requirements>

<implementation>
Follow this approach:

1. Read the documentation structure JSON:
   ```bash
   !cat mql5_docs_structure.json
   ```

2. For each of the 37 main sections:
   - Use webReader to fetch the page content
   - Parse and structure the content into markdown format
   - Save to .claude/skills/mql5/references/[section-name].md

3. File naming convention:
   - Use kebab-case for filenames
   - Match the section names from the JSON
   - Example: "Language Basics" → "language_basics.md"

4. Content structure for each reference file:
   ```markdown
   # [Section Name]

   **URL**: [documentation URL]
   **Last Updated**: [date]

   ## Overview
   [Description from JSON]

   ## Subsections
   [List and detail each subsection]

   ## Functions/Classes
   [Document all functions and classes with signatures]

   ## Examples
   [Include code examples from the docs]

   ## See Also
   [Related sections]
   ```

5. After fetching all sections, create references/INDEX.md:
   ```markdown
   # MQL5 Documentation Index

   Complete index of all MQL5 documentation sections available locally.

   ## Language Fundamentals
   - [Language Basics](language_basics.md) - Syntax, types, operators, OOP
   - [Constants](constants_structures.md) - Built-in constants and enumerations
   [... etc for all sections]
   ```

6. Update .claude/skills/mql5/SKILL.md:
   - Update the reference documentation list to include ALL sections
   - Ensure the "Access Documentation" section is complete

7. Handle errors:
   - If a page fails to fetch, log it but continue with others
   - Create a file called references/MISSING.md to list any sections that couldn't be fetched
</implementation>

<output>
Files created/updated:
- .claude/skills/mql5/references/*.md - All 37+ documentation sections
- .claude/skills/mql5/references/INDEX.md - Master index file
- .claude/skills/mql5/references/MISSING.md - List of any sections that failed to fetch (if applicable)
- .claude/skills/mql5/SKILL.md - Updated with complete reference list
</output>

<verification>
After completion, verify:
1. All 37 main sections have corresponding .md files in references/
2. INDEX.md exists and lists all sections
3. SKILL.md references all available documentation
4. Each reference file contains structured markdown content
5. Code examples are properly formatted in markdown code blocks
6. All URLs are preserved for online reference

Run this check:
```bash
ls -1 .claude/skills/mql5/references/*.md | wc -l
```
Expected: 40+ files (including INDEX.md and any additional references)
</verification>

<success_criteria>
- Complete MQL5 documentation available offline in .claude/skills/mql5/
- All 37 main sections from https://www.mql5.com/en/docs are documented
- Easy navigation through INDEX.md
- SKILL.md provides complete guide to available references
- Developer can access any MQL5 documentation without internet connection
</success_criteria>
