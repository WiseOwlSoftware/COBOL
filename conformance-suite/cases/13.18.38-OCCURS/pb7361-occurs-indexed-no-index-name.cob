*>--- conformance-case
*> id: pb7361-occurs-indexed-no-index-name
*> rules: [FMT-13.18.38.2]
*> source-format: free
*> portable: unverified
*>---
*> ISO 13.18.38.2 prints [ INDEXED BY { index-name-1 } ... ] with BY not underlined: BY may be
*> omitted, and index-name-1 may not. INDEXED followed by the separator period lacks the
*> index-name, and the refusal names it (COBOL0310), never a missing BY.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7361N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 3 INDEXED.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
