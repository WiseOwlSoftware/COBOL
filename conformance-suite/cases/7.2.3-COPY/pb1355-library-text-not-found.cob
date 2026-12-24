*>--- conformance-case
*> id: pb1355-library-text-not-found
*> rules: [GR-7.2.3.4-1, DOC-A.1-40, 2014-DOC-A.1-37, 2014-GR-7.2.2.3-3]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:7.2.3.4 GR1 "Text-name-1 or literal-1 identifies the library
*> text to be processed by the COPY statement" and GR2 "Library-name-1
*> names a resource that shall be available to the compiler and shall
*> provide access to the library text" (cite.py --check: OK §2023:7.2.3.4 GR1
*> and 2)). No library text PB1355NONE exists anywhere the default COBOL
*> library looks (DOC-A.1-40), so the COPY is COBOL3620 at every edition
*> (kb/Work PB1355). Before, the COPY became a comment with no
*> diagnostic and the program compiled without the copied text.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1355NF.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY PB1355NONE.
01 W PIC X(2) VALUE "OK".
PROCEDURE DIVISION.
    DISPLAY W
    STOP RUN.
