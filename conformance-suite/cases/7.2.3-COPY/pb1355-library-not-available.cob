*>--- conformance-case
*> id: pb1355-library-not-available
*> rules: [GR-7.2.3.4-2, DOC-A.1-40, 2014-DOC-A.1-37]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:7.2.3.4 GR2 "Library-name-1 names a resource that shall be
*> available to the compiler and shall provide access to the library
*> text" (cite.py --check: OK §2023:7.2.3.4 GR2). No library PB1355NOLIB is
*> available, so the COPY is COBOL3620 (kb/Work PB1355) - the text is
*> NOT taken from the default library instead (DOC-A.1-40: no fallback).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1355NL.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY PB1355NONE OF PB1355NOLIB.
01 W PIC X(2) VALUE "OK".
PROCEDURE DIVISION.
    DISPLAY W
    STOP RUN.
