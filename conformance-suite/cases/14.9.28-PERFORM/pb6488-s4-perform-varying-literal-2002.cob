*>--- conformance-case
*> id: pb6488-s4-perform-varying-literal-2002
*> rules: [SR-14.9.28.3-3]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S4: an alphanumeric literal in a PERFORM VARYING phrase. At --std 2002 the message cites this edition's own
*> rules (checked with cite.py --check: §2002:14.8.27.2 SR3, §2002:8.8.1, §2002:8.3.1.2.1), never the §2023 ones.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S4P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
    PERFORM VARYING I FROM "A" BY 1 UNTIL I > 3
        CONTINUE
    END-PERFORM
    STOP RUN.
