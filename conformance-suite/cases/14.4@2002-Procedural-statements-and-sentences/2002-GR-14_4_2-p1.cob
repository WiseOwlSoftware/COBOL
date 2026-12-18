      *>--- conformance-case
      *> id: 2002-GR-14_4_2-p1
      *> rules: [2002-GR-14.4.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4.2 p1 (Procedural statements and sentences). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Y PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1
               DISPLAY "A"
               IF Y = 2
                   DISPLAY "B"
               ELSE
                   DISPLAY "C"
               END-IF
               DISPLAY "D"
           END-IF
           DISPLAY "E"
           MOVE 0 TO X
           IF X = 1
               DISPLAY "F"
           END-IF
           DISPLAY "G"
           IF X = 1
               DISPLAY "H".
           DISPLAY "I".
           STOP RUN.
