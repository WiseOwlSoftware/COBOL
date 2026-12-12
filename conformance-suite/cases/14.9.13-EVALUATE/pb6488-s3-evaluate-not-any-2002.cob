*>--- conformance-case
*> id: pb6488-s3-evaluate-not-any-2002
*> rules: [FMT-14.9.13.2]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: EVALUATE with NOT before ANY (the general format). At --std 2002 the message cites this edition's own clause
*> (checked with cite.py --check in §2002:14.8.12.1), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S3Y07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1.
01 Y PIC 9 VALUE 2.
PROCEDURE DIVISION.
    EVALUATE X WHEN NOT ANY DISPLAY "A" END-EVALUATE
    STOP RUN.
