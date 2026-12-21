      *>--- conformance-case
      *> id: SR-8_7_5_2-8
      *> rules: [SR-8.7.5.2-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR8 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       01 C PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           IF A NOT = B
              DISPLAY "1 NOT = UNEQUAL TRUE"
           ELSE
              DISPLAY "1 NOT = UNEQUAL FALSE"
           END-IF
           IF A NOT = C
              DISPLAY "2 NOT = EQUAL TRUE"
           ELSE
              DISPLAY "2 NOT = EQUAL FALSE"
           END-IF
           IF A IS NOT EQUAL TO B
              DISPLAY "3 NOT EQUAL UNEQUAL TRUE"
           ELSE
              DISPLAY "3 NOT EQUAL UNEQUAL FALSE"
           END-IF
           IF A NOT EQUAL C
              DISPLAY "4 NOT EQUAL EQUAL TRUE"
           ELSE
              DISPLAY "4 NOT EQUAL EQUAL FALSE"
           END-IF
           STOP RUN.
