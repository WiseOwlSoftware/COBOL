*>--- conformance-case
*> id: float_compare
*> rules: [GR-8.8.4.2.1-1, 2014-GR-8.8.4.1.1.3-p2, 2014-SR-8.8.4.1.1-1]
*> accept: [2002, 2014]
*> requires: [2002-B.3-5, 2014-A.3-16]
*> source-format: free
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMP.
      *> float vs fixed-point (algebraic value, §2023:8.8.4.2.4) and float vs integer.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F USAGE FLOAT-LONG.
       01 WS-X PIC S9(3)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10.5 TO WS-F.
           MOVE 10.50 TO WS-X.
           IF WS-F = WS-X
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF.
           IF WS-F > 10
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF.
           STOP RUN.
