      *>--- conformance-case
      *> id: 2002-GR-14_4_2_2-p3
      *> rules: [2002-GR-14.4.2.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4.2.2 p3 (Scope of statements). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESTST2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
           ADD 1 TO N
               ON SIZE ERROR
                   IF N = 9
                       DISPLAY "NESTED-IF-RAN"
                   END-IF
                   DISPLAY "STILL-IN-SIZE-ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO-ERROR"
           END-ADD
           DISPLAY "DONE"
           STOP RUN.
