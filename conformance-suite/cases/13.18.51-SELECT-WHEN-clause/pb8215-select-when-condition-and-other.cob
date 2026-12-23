*>--- conformance-case
*> id: pb8215-select-when-condition-and-other
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1]
*> requires: [A.4.8]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8215. OTHER is a reserved word of two formats: the SELECT WHEN clause, where it stands in place of condition-name-1,
*> and the WHEN OTHER phrase of EVALUATE (and, from 2023, of PERFORM). SELECT WHEN prints condition-name-1 or OTHER, one of the
*> two (§2002:13.16.49.1, §2014:13.18.51.1, §2023:13.18.51.2): after C1 the clause is complete, and OTHER begins no clause. Why it
*> can fail: the refusal is about the imperative-statement of a WHEN OTHER phrase, which the program does not write.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8215.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8215.dat".
DATA DIVISION.
FILE SECTION.
FD F.
01 R1 SELECT WHEN C1 OTHER.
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
