*>--- conformance-case
*> id: pb8215-when-other-without-statement
*> rules: [FMT-14.9.13.2, 2002-FMT-14.8.12.1, 2014-FMT-14.9.12.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8215. The other side: in EVALUATE the WHEN OTHER phrase is written, last, without the imperative-statement its
*> bracket holds (§1985:VI.6.13.2, §2002:14.8.12.1, §2014:14.9.12.1, §2023:14.9.13.2). Why it can fail: the diagnosis of the
*> phrase is lost with the ones that named it where no such phrase is written.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8215.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8215.dat".
DATA DIVISION.
FILE SECTION.
FD F.
01 R1.
    05 T PIC X.
        88 C1 VALUE "1".
01 R2.
    05 U PIC X(3).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN.
    EVALUATE N
        WHEN 1 DISPLAY "1"
        WHEN OTHER
    END-EVALUATE.
    STOP RUN.
