*>--- conformance-case
*> id: pb6488-s3-string-into-justified-2002
*> rules: [SR-14.9.43.3-5]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: STRING INTO an identifier-3 described with JUSTIFIED (SR4). At --std 2002 the message cites this edition's own clause
*> (checked with cite.py --check in §2002:14.8.39.2 SR4), never the §2023 one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S3Y02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(3) VALUE "ABC".
01 R PIC X(5).
01 RJ PIC X(5) JUSTIFIED RIGHT.
01 N PIC 9(3) VALUE 123.
PROCEDURE DIVISION.
    STRING S DELIMITED BY SIZE INTO RJ
    STOP RUN.
