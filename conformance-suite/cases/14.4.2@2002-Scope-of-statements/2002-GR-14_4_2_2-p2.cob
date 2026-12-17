      *>--- conformance-case
      *> id: 2002-GR-14_4_2_2-p2
      *> rules: [2002-GR-14.4.2.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4.2.2 p2 (Scope of statements). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A = 1
               IF B = 2
                   DISPLAY "X"
               ELSE
                   DISPLAY "Y"
           ELSE
               DISPLAY "Z".
           MOVE 1 TO A
           IF A = 1
               IF B = 2
                   DISPLAY "X"
               ELSE
                   DISPLAY "Y".
           MOVE 2 TO A
           IF A = 1
               IF B = 2
                   DISPLAY "X"
               ELSE
                   DISPLAY "W".
           DISPLAY "END"
           STOP RUN.
