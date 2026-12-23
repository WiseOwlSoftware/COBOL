*>--- conformance-case
*> id: pb5577-content-entry-under-constant-record
*> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:13.18.63.3 SR25: "A format 3, 4, or 5 VALUE clause shall not be specified in any data
*> description entry that contains the CONSTANT RECORD clause, or in any data description entry subordinate
*> to a data description entry that contains the CONSTANT RECORD clause." The format-5 leg: a nameless
*> content-validation entry (§2023:13.16.2 format 4) under X, which is subordinate to the CONSTANT RECORD
*> entry CR. CONSTANT RECORD is a COBOL-2014 introduction. MEASURED BEFORE: compiled clean (kb/Work PB5577).
*> (COBOL2406)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5577CR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 X PIC X VALUE "A".
    88 VALUE "A" THRU "Z" IS VALID.
PROCEDURE DIVISION.
MAIN.
    DISPLAY X
    STOP RUN.
