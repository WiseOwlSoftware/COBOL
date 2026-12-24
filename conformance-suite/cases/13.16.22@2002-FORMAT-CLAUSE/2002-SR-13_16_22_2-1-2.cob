*>--- conformance-case
*> id: 2002-SR-13_16_22_2-1-2
*> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1, SR-13.18.24.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.22.2 SR1: "If more than one record description entry is associated with a file description entry in which
*> the FORMAT clause is specified, each of these record description entries shall contain a SELECT WHEN clause." A
*> refusal: the file has a FORMAT clause and two record description entries, and neither has a SELECT WHEN clause. A
*> compiler that accepts them has no rule to select the description of a record.
*> The later texts have the same rule: §2014:13.18.24.2 SR1, §2023:13.18.24.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTNOSEL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "FMTNOSEL"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F1 FORMAT CHARACTER DATA
    RECORD CONTAINS 6 TO 8 CHARACTERS.
01  REC-ONE.
    05 R1-TYPE PIC X.
    05 R1-DATA PIC X(5).
01  REC-TWO.
    05 R2-TYPE PIC X.
    05 R2-NUM  PIC 9(7).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
