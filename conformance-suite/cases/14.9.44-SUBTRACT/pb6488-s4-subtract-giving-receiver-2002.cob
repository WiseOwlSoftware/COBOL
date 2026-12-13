*>--- conformance-case
*> id: pb6488-s4-subtract-giving-receiver-2002
*> rules: [SR-14.9.44.3-4]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S4: an alphanumeric arithmetic resultant. At --std 2002 the message cites this edition's own syntax rule
*> (checked with cite.py --check in §2002:14.8.40.2 SR4), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S4S1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "AB".
01 N PIC 9(4) VALUE 7.
PROCEDURE DIVISION.
    SUBTRACT 1 FROM N GIVING A
    STOP RUN.
