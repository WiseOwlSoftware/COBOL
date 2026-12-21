      *>--- conformance-case
      *> id: SR-8_7_5_2-7
      *> rules: [SR-8.7.5.2-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR7 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 42.
       01 B PIC 9(3) VALUE 42.
       01 C PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           IF A = B
               DISPLAY "A=B TRUE"
           ELSE
               DISPLAY "A=B FALSE"
           END-IF
           IF A = C
               DISPLAY "A=C TRUE"
           ELSE
               DISPLAY "A=C FALSE"
           END-IF
           IF A EQUAL TO B
               DISPLAY "A EQUAL TO B TRUE"
           ELSE
               DISPLAY "A EQUAL TO B FALSE"
           END-IF
           IF NOT A = C
               DISPLAY "NOT A=C TRUE"
           ELSE
               DISPLAY "NOT A=C FALSE"
           END-IF
           STOP RUN.
