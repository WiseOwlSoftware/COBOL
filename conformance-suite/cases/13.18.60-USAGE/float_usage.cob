*>--- conformance-case
*> id: float_usage
*> rules: [GR-13.18.60.4-13, 2014-DOC-A.3-16, 2014-FMT-13.18.60.1,
*>    2014-GR-14.6.8.2-1]
*> accept: [2002, 2014]
*> requires: [2002-B.3-5, 2014-A.3-16]
*> source-format: free
*>---
      *> ISO 13.18 — standard floating-point USAGE FLOAT-SHORT (IEEE-754 single = COMP-1), FLOAT-LONG
      *> (IEEE-754 double = COMP-2), and FLOAT-EXTENDED (mapped to double — .NET has no native quad).
      *> 10.5*2 = 21, 100.25*4 = 401, 250.5*2 = 501.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S USAGE FLOAT-SHORT.
       01 WS-L FLOAT-LONG.
       01 WS-X USAGE FLOAT-EXTENDED.
       01 WS-R PIC 9(4).
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10.5 TO WS-S.
           COMPUTE WS-R = WS-S * 2.
           MOVE WS-R TO WS-R-E
           DISPLAY "S=" WS-R-E.
           MOVE 100.25 TO WS-L.
           COMPUTE WS-R = WS-L * 4.
           MOVE WS-R TO WS-R-E
           DISPLAY "L=" WS-R-E.
           MOVE 250.5 TO WS-X.
           COMPUTE WS-R = WS-X * 2.
           MOVE WS-R TO WS-R-E
           DISPLAY "X=" WS-R-E.
           STOP RUN.
