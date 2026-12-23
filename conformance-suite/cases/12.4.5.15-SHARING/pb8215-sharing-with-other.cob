*>--- conformance-case
*> id: pb8215-sharing-with-other
*> rules: [FMT-12.4.5.15.2, 2002-FMT-12.3.4.15.1, 2014-FMT-12.4.4.14.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8215. OTHER is a reserved word of two formats: the SELECT WHEN clause, where it stands in place of condition-name-1,
*> and the WHEN OTHER phrase of EVALUATE (and, from 2023, of PERFORM). The SHARING clause prints SHARING WITH and then ALL OTHER,
*> NO OTHER or READ ONLY (§2002:12.3.4.15.1, §2014:12.4.4.14.1, §2023:12.4.5.15.2). Why it can fail: the refusal is about the
*> imperative-statement of a WHEN OTHER phrase, which the program does not write.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8215.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8215.dat" SHARING WITH OTHER.
DATA DIVISION.
FILE SECTION.
FD F.
01 R1.
    05 T PIC X.
        88 C1 VALUE "1".
01 R2.
    05 U PIC X(3).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
