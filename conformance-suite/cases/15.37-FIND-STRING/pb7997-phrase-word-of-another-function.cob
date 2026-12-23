*>--- conformance-case
*> id: pb7997-phrase-word-of-another-function
*> rules: [FMT-15.37.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.37.2 prints the phrases LAST, START AFTER and ANYCASE. FIRST is none of them and is no argument either, so the reference is
*> refused, and the message says the word belongs to no phrase of the general format there, not that the function has none.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7997FS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) VALUE "aba".
01 T PIC 9(3).
PROCEDURE DIVISION.
    MOVE FUNCTION FIND-STRING (X "a" FIRST) TO T.
    STOP RUN.
