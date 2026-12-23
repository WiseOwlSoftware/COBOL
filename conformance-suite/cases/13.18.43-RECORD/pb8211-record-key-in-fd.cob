*>--- conformance-case
*> id: pb8211-record-key-in-fd
*> rules: [2002-FMT-13.16.41.1, FMT-13.18.43.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. The other reading of the word after RECORD: `RECORD KEY IS R` is a clause of the file control entry
*> (§2002:12.3.4.1, §2014:12.4.4.1, §2023:12.4.5.1), and no format of the file description entry (§2002:13.3.4.1, §2014:13.4.4.1,
*> §2023:13.4.5.2) contains it. Why it can fail: once RECORD takes a constant-name, the clause is refused as a RECORD clause whose
*> operand is wrong, or is accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211X.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8211x.dat".
DATA DIVISION.
FILE SECTION.
FD F RECORD KEY IS R.
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
