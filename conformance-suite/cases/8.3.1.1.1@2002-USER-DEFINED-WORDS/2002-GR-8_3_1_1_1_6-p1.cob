      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_6-p1
      *> rules: [2002-GR-8.3.1.1.1.6-p1, 2014-GR-8.3.1.1.1.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.6 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 99 VALUE 5.
           88  IS-FIVE      VALUE 5.
           88  IS-ODD-SMALL VALUE 1 3 5 7 9.
           88  IN-RANGE     VALUE 10 THRU 20.
       01  WS-CODE-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-STATUS
           MOVE 15 TO WS-CODE
           PERFORM SHOW-STATUS
           SET IS-FIVE TO TRUE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           STOP RUN.
       SHOW-STATUS.
           IF IS-FIVE
               DISPLAY "FIVE"
           ELSE
               DISPLAY "NOT FIVE"
           END-IF
           IF IS-ODD-SMALL
               DISPLAY "ODD"
           ELSE
               DISPLAY "NOT ODD"
           END-IF
           IF IN-RANGE
               DISPLAY "RANGE"
           ELSE
               DISPLAY "NOT RANGE"
           END-IF.
