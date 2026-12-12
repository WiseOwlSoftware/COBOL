*>--- conformance-case
*> id: pb6488-s3-evaluate-object-count-2002
*> rules: [SR-14.9.13.3-2]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: EVALUATE with fewer selection objects than selection subjects (SR2). At --std 2002 the message cites this edition's own clause
*> (checked with cite.py --check in §2002:14.8.12.2 SR2), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S3Y06.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1.
01 Y PIC 9 VALUE 2.
PROCEDURE DIVISION.
    EVALUATE X ALSO Y WHEN 1 DISPLAY "A" END-EVALUATE
    STOP RUN.
