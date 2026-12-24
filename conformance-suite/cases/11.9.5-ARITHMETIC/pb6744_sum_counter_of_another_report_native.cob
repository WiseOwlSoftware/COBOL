      *>--- conformance-case
      *> id: pb6744_sum_counter_of_another_report_native
      *> rules: [GR-11.9.5.2-4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-5, 2014-A.3-16, 2014-A.4.2, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6756 - a SUM clause whose addend is the sum counter of
      *> an entry of ANOTHER report description, the counter adding
      *> FLOAT-LONG values, is an operation of native arithmetic under
      *> ARITHMETIC IS STANDARD:
      *> "When a data item described with a usage of binary-char,
      *> binary-short, binary-long, binary-double, float-short,
      *> float-long, or float-extended is an operand in an arithmetic
      *> expression, an arithmetic statement, the SUM clause, or certain
      *> integer and numeric functions, the techniques used shall be
      *> those specified for native arithmetic."
      *>   cite.py: OK  §2002:8.8.1.3
      *> DERIVATION. Three GENERATE DETA statements each add F, the
      *> FLOAT-LONG 0.1, into SA when DETA is processed. SB names SA,
      *> an entry of a different report group description, so adding
      *> takes place when the group containing SA is processed: RA's
      *> final control footing, at TERMINATE RA. Before it SB is zero.
      *> After it SB is SA's counter, the binary64 running sum of three
      *> 0.1, 0.30000000000000004; standard decimal arithmetic would
      *> give 0.30000000000000000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6744C.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb6744ca.txt".
           SELECT PB ASSIGN TO "pb6744cb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PA REPORT IS RA.
       FD  PB REPORT IS RB.
       WORKING-STORAGE SECTION.
       01  F    USAGE FLOAT-LONG VALUE 0.1.
       01  SB-E PIC +9.99999999999999999.
       REPORT SECTION.
       RD  RA CONTROLS ARE FINAL.
       01  DETA TYPE DETAIL LINE PLUS 1.
           05  SRCA COLUMN 1 PIC 9V9(17) SOURCE F.
       01  CFA TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SA COLUMN 1 PIC 9V9(17) SUM SRCA.
       RD  RB CONTROLS ARE FINAL.
       01  DETB TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 VALUE 1.
       01  CFB TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SB COLUMN 1 PIC 9V9(17) SUM SA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PA PB.
           INITIATE RA RB.
           PERFORM 3 TIMES
              GENERATE DETA
           END-PERFORM.
           MOVE SB TO SB-E.
           DISPLAY "BEFORE=" SB-E.
           TERMINATE RA.
           MOVE SB TO SB-E.
           DISPLAY "AFTER=" SB-E.
           TERMINATE RB.
           CLOSE PA PB.
           STOP RUN.
