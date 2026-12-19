      *>--- conformance-case
      *> id: 2002-SR-14_8_8_2-1
      *> rules: [2002-SR-14.8.8.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.8.2 SR1 (CONTINUE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1
               CONTINUE
           ELSE
               DISPLAY "WRONG"
           END-IF
           EVALUATE X
               WHEN 1 CONTINUE
               WHEN OTHER DISPLAY "BAD"
           END-EVALUATE
           ADD X TO X
               ON SIZE ERROR CONTINUE
               NOT ON SIZE ERROR
               MOVE X TO X-E
               DISPLAY "SUM " X-E
           END-ADD
           CONTINUE.
           DISPLAY "OK"
           STOP RUN.
