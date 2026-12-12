*>--- conformance-case
*> id: pb6488-s3-unstring-delimiter-in-without-delimited-2002
*> rules: [SR-14.9.48.3-7]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: UNSTRING DELIMITER IN without DELIMITED BY (SR7). At --std 2002 the message cites this edition's own clause
*> (checked with cite.py --check in §2002:14.8.44.2 SR7), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S3Y05.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(8) VALUE "AB,CD,EF".
01 N PIC 9(3) VALUE 123.
01 A PIC X(4).
01 B PIC X(4).
01 D PIC X(2).
PROCEDURE DIVISION.
    UNSTRING S INTO A DELIMITER IN D
    STOP RUN.
