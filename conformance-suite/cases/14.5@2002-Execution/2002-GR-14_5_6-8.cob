      *>--- conformance-case
      *> id: 2002-GR-14_5_6-8
      *> rules: [2002-GR-14.5.6-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR8 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-C IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(80).
       01 WS-B PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO LOC-C
           MOVE FUNCTION LOCALE-DATE("20240315") TO WS-A
           MOVE FUNCTION LOCALE-DATE("20240315" LOC-C) TO WS-B
           IF WS-A = WS-B
               DISPLAY "DATE SAME"
           ELSE
               DISPLAY "DATE DIFF"
           END-IF
           MOVE FUNCTION LOCALE-TIME("143000") TO WS-A
           MOVE FUNCTION LOCALE-TIME("143000" LOC-C) TO WS-B
           IF WS-A = WS-B
               DISPLAY "TIME SAME"
           ELSE
               DISPLAY "TIME DIFF"
           END-IF
           STOP RUN.
