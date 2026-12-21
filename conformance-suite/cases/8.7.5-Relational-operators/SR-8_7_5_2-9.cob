      *>--- conformance-case
      *> id: SR-8_7_5_2-9
      *> rules: [SR-8.7.5.2-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR9 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 5.
       01 C PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A >= B
               DISPLAY "EQUAL-TRUE"
           ELSE
               DISPLAY "EQUAL-FALSE"
           END-IF
           IF A >= C
               DISPLAY "GREATER-TRUE"
           ELSE
               DISPLAY "GREATER-FALSE"
           END-IF
           IF C >= A
               DISPLAY "LESS-TRUE"
           ELSE
               DISPLAY "LESS-FALSE"
           END-IF
           IF NOT C >= A
               DISPLAY "NOT-LESS-TRUE"
           ELSE
               DISPLAY "NOT-LESS-FALSE"
           END-IF
           STOP RUN.
