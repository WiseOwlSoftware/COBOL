*>--- conformance-case
*> id: pb9180-index-name-plus-counter-in-subscript
*> rules: [FMT-8.4.2.3.2, SR-8.4.3.15.3-1, 2014-SR-8.4.2.15.2-1, 2002-SR-8.4.2.14.2-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.2.3.2 writes a subscript as ALL, arithmetic-expression-1 or index-name-1 optionally followed by + or - and
*> integer-1. PAGE-COUNTER is an identifier, never integer-1, and an index-name is no operand of
*> arithmetic-expression-1, so IX + PAGE-COUNTER is refused as IX + N is.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9180B.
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
    SET IX TO 1
    DISPLAY E(IX + PAGE-COUNTER)
    STOP RUN.
