*>--- conformance-case
*> id: pb9180-counter-qualified-by-a-constant-reference-modifier
*> rules: [FMT-8.4.3.15.2, SR-8.4.3.15.3-2, 2014-SR-8.4.2.15.2-2, 2002-SR-8.4.2.14.2-2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.3.15.2 (§2014:8.4.2.15.1, §2002:8.4.2.14.1) qualifies a report counter by report-name-1 alone. K is a
*> constant-name, so the reference as a leftmost-position is refused; read as the constant K it would silently mean 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9180D.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRF ASSIGN TO "pb9180p.dat" ORGANIZATION SEQUENTIAL.
    SELECT RPF ASSIGN TO "pb9180r.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD PRF LINAGE IS 20 LINES.
01 PR PIC X(20).
FD RPF REPORT IS R1.
WORKING-STORAGE SECTION.
01 N PIC 9(2) VALUE 2.
01 K CONSTANT AS 2.
01 A PIC X(8) VALUE "ABCDEFGH".
01 T VALUE "ABCDEFGH".
   05 E PIC X OCCURS 8 INDEXED BY IX.
REPORT SECTION.
RD R1 PAGE LIMIT 20.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
PROCEDURE DIVISION.
MAIN.
    DISPLAY A(PAGE-COUNTER OF K : 1)
    STOP RUN.
