*>--- conformance-case
*> id: pb6488-s4-cancel-numeric-target-2014
*> rules: [SR-14.9.5.3-1]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S4: a numeric CANCEL target. At --std 2014 the message cites this edition's own syntax rule
*> (checked with cite.py --check in §2014:14.9.5.2 SR1), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S4C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 7.
PROCEDURE DIVISION.
    CANCEL N
    STOP RUN.
