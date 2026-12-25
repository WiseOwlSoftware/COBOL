      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_3_3-1
      *> rules: [2002-GR-8.8.4.1.3.3-1, 2014-FMT-8.8.4.1.3.1,
      *>    2002-FMT-8.8.4.1.3.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.3.3 GR1 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLCLASS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
           05 E PIC X OCCURS 0 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           IF G ALPHABETIC
               DISPLAY "ALPHABETIC TRUE"
           ELSE
               DISPLAY "ALPHABETIC FALSE"
           END-IF
           IF G NOT ALPHABETIC
               DISPLAY "NOT ALPHABETIC TRUE"
           ELSE
               DISPLAY "NOT ALPHABETIC FALSE"
           END-IF
           IF G NUMERIC
               DISPLAY "NUMERIC TRUE"
           ELSE
               DISPLAY "NUMERIC FALSE"
           END-IF
           STOP RUN.
