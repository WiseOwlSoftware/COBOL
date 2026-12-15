*>--- conformance-case
*> id: pb6488-s4-linage-counter-receiving-2002
*> rules: [SR-8.4.3.14.3-2]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S4: LINAGE-COUNTER written as a receiving operand. At --std 2002 the message cites this edition's own syntax rule
*> (checked with cite.py --check in §2002:8.4.2.13.2 SR2), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S4L.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT-FILE ASSIGN TO "p6488s4l.txt"
        ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD PRT-FILE LINAGE IS 10.
01 PRT-REC PIC X(10).
PROCEDURE DIVISION.
    MOVE 1 TO LINAGE-COUNTER
    STOP RUN.
