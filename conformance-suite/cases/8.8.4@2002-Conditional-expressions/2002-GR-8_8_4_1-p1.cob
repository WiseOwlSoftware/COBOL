      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1-p1
      *> rules: [2002-GR-8.8.4.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1 p1 (Conditional expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 5.
          88 WS-FIVE VALUE 5.
       01 WS-B PIC X VALUE "A".
       PROCEDURE DIVISION.
           IF (WS-A > 3)
               DISPLAY "REL TRUE"
           ELSE
               DISPLAY "REL FALSE"
           END-IF
           IF ((WS-A < 3))
               DISPLAY "REL2 TRUE"
           ELSE
               DISPLAY "REL2 FALSE"
           END-IF
           IF (WS-B IS ALPHABETIC)
               DISPLAY "CLASS TRUE"
           ELSE
               DISPLAY "CLASS FALSE"
           END-IF
           IF (WS-FIVE)
               DISPLAY "COND TRUE"
           ELSE
               DISPLAY "COND FALSE"
           END-IF
           IF (WS-A IS ZERO)
               DISPLAY "SIGN TRUE"
           ELSE
               DISPLAY "SIGN FALSE"
           END-IF
           STOP RUN.
