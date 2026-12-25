      *>--- conformance-case
      *> id: pb7846_report_seven_levels_are_legal
      *> rules: [SR-13.18.38.3-10, 2014-SR-13.18.38.2-10, 2002-SR-13.16.36.2-9,
      *>    SR-13.18.14.3-10, 2014-SR-13.18.14.2-10,
      *>    2002-SR-13.16.14.2-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2002 13.16.36.2 SR9 (2014 13.18.38.2 SR10, 2023 13.18.38.3 SR10), headed "FORMATS 1 AND 3" (format 3 is
      *> report-writer): "If the DEPENDING ON phrase is not specified, an OCCURS clause may be subordinate to a data description
      *> entry that contains another OCCURS clause as long as the number of subscripts required does not exceed seven."
      *> The control of the pb7846-report-* refusals: seven levels are legal, whichever clause makes them. CA is in seven entries
      *> with an OCCURS clause; CB is in six and has a multiple COLUMN clause, CL in a multiple LINE clause and six, each
      *> "functionally equivalent to" one simple OCCURS clause (2002 13.16.14.3 GR12 and 13.16.33.3 GR9).
      *> Derivation: INITIATE sets every sum counter to zero, and "It is permissible for procedure division statements to alter
      *> the content of sum counters" (2002 13.16.52.3 GR12). The second occurrence of each counter is set to 5, 6 and 4, so
      *> the first stays 0. No GENERATE runs, so nothing is added.
      *> Why it can fail: the limit asked one level too early, or a seventh subscript that selects another counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7846X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7846X.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 7.
       01  WS-R PIC X.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           02  OCCURS 1 TIMES.
           03  OCCURS 1 TIMES.
           04  OCCURS 1 TIMES.
           05  OCCURS 1 TIMES.
           06  OCCURS 1 TIMES.
           07  OCCURS 1 TIMES.
           08  OCCURS 2 TIMES.
           09  CA COLUMN PLUS 1 PIC 9 SUM WS-A.
       01  D2 TYPE DE LINE PLUS 1.
           02  OCCURS 1 TIMES.
           03  OCCURS 1 TIMES.
           04  OCCURS 1 TIMES.
           05  OCCURS 1 TIMES.
           06  OCCURS 1 TIMES.
           07  OCCURS 1 TIMES.
           08  CB COLUMNS PLUS 1 PLUS 2 PIC 9 SUM WS-A.
       01  D3 TYPE DE.
           02  LINES PLUS 1 PLUS 2.
           03  OCCURS 1 TIMES.
           04  OCCURS 1 TIMES.
           05  OCCURS 1 TIMES.
           06  OCCURS 1 TIMES.
           07  OCCURS 1 TIMES.
           08  OCCURS 1 TIMES.
           09  CL COLUMN PLUS 1 PIC 9 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO CA (1 1 1 1 1 1 2).
           MOVE 6 TO CB (1 1 1 1 1 1 2).
           MOVE 4 TO CL (2 1 1 1 1 1 1).
           MOVE CA (1 1 1 1 1 1 1) TO WS-R.
           DISPLAY "CA1 " WS-R.
           MOVE CA (1 1 1 1 1 1 2) TO WS-R.
           DISPLAY "CA2 " WS-R.
           MOVE CB (1 1 1 1 1 1 1) TO WS-R.
           DISPLAY "CB1 " WS-R.
           MOVE CB (1 1 1 1 1 1 2) TO WS-R.
           DISPLAY "CB2 " WS-R.
           MOVE CL (1 1 1 1 1 1 1) TO WS-R.
           DISPLAY "CL1 " WS-R.
           MOVE CL (2 1 1 1 1 1 1) TO WS-R.
           DISPLAY "CL2 " WS-R.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "OK".
           STOP RUN.
