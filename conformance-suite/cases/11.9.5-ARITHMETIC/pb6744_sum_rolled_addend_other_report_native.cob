      *>--- conformance-case
      *> id: pb6744_sum_rolled_addend_other_report_native
      *> rules: [GR-11.9.5.2-4, 2014-FMT-13.18.38.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-5, 2014-A.3-16, 2014-A.4.2, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6744 - a SUM clause whose addend is a SOURCE entry of
      *> ANOTHER report description (§2023:13.18.54.3 SR4g), one with no
      *> SUM clause, whose SOURCE names a FLOAT-LONG table element
      *> subscripted by that entry's VARYING counter, is still an
      *> operation of native arithmetic under ARITHMETIC IS STANDARD:
      *> "Standard arithmetic is a standard method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions"
      *>   cite.py: OK  §2002:8.8.1.3  (Standard arithmetic)
      *> DERIVATION. Each GENERATE DETA presents FLT(1..3), three
      *> FLOAT-LONG 0.1 (binary64 0.1000000000000000055511151231257827),
      *> and each presentation adds to SA (RA, SRCA's own report) and to
      *> SB (RB, which names SRCA OF RA). Three presentations make nine
      *> native additions: the binary64 running sum
      *> 0.8999999999999999 (the exact value of that double is
      *> 0.899999999999999911182158029987), stored in the counters' 17
      *> decimals as 0.89999999999999991. Standard decimal arithmetic
      *> would give the exact 0.9 (0.90000000000000000). ACC is the same
      *> nine additions by the ADD statement, native by the same clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6744A.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb6744a.txt".
           SELECT PB ASSIGN TO "pb6744b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PA REPORT IS RA.
       FD  PB REPORT IS RB.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  FLT USAGE FLOAT-LONG VALUE 0.1 OCCURS 3 TIMES.
       01  ACC  PIC 9V9(17) VALUE 0.
       01  I    PIC 9.
       01  SA-E PIC +9.99999999999999999.
       01  SB-E PIC +9.99999999999999999.
       01  ACC-E PIC Z9.99999999999999999.
       REPORT SECTION.
       RD  RA CONTROLS ARE FINAL.
       01  DETA TYPE DETAIL LINE PLUS 1.
           05  SRCA COLUMN 1 PIC 9V9(17) OCCURS 3 TIMES STEP 20
               VARYING K FROM 1 BY 1 SOURCE FLT(K).
       01  CFA TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SA COLUMN 1 PIC 9V9(17) SUM SRCA.
       RD  RB CONTROLS ARE FINAL.
       01  DETB TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 VALUE 1.
       01  CFB TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SB COLUMN 1 PIC 9V9(17) SUM SRCA OF RA.
       PROCEDURE DIVISION.
           OPEN OUTPUT PA PB
           INITIATE RA RB
           PERFORM 3 TIMES
              GENERATE DETA
              PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                 ADD FLT(I) TO ACC
              END-PERFORM
           END-PERFORM
           MOVE SA TO SA-E
           DISPLAY "SA=" SA-E
           MOVE SB TO SB-E
           DISPLAY "SB=" SB-E
           MOVE ACC TO ACC-E
           DISPLAY "ACC=" ACC-E
           IF SB = ACC
              DISPLAY "SB EQUALS ACC"
           ELSE
              DISPLAY "SB DIFFERS"
           END-IF
           TERMINATE RA RB
           CLOSE PA PB
           STOP RUN.
