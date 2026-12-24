      *>--- conformance-case
      *> id: 2002-GR-14_5_6-1
      *> rules: [2002-GR-14.5.6-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE-1   PIC X(80).
       01  WS-DATE-2   PIC X(80).
       01  WS-TIME-1   PIC X(80).
       01  WS-TIME-2   PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE("20021231") TO WS-DATE-1
           MOVE FUNCTION LOCALE-TIME("235959") TO WS-TIME-1
           SET LOCALE LC_ALL TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20021231") TO WS-DATE-2
           MOVE FUNCTION LOCALE-TIME("235959") TO WS-TIME-2
           IF WS-DATE-1 = WS-DATE-2
               DISPLAY "DATE SAME"
           ELSE
               DISPLAY "DATE DIFFERENT"
           END-IF
           IF WS-TIME-1 = WS-TIME-2
               DISPLAY "TIME SAME"
           ELSE
               DISPLAY "TIME DIFFERENT"
           END-IF
           STOP RUN.
