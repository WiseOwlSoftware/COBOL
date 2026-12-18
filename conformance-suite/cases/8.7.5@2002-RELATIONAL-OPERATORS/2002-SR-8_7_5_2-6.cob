      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-6
      *> rules: [2002-SR-8.7.5.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR6 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 5.
       01 B PIC 9(2) VALUE 5.
       01 C PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = B
               DISPLAY "A = B TRUE"
           ELSE
               DISPLAY "A = B FALSE"
           END-IF
           IF A EQUAL TO B
               DISPLAY "A EQUAL TO B TRUE"
           ELSE
               DISPLAY "A EQUAL TO B FALSE"
           END-IF
           IF A = C
               DISPLAY "A = C TRUE"
           ELSE
               DISPLAY "A = C FALSE"
           END-IF
           IF A EQUAL TO C
               DISPLAY "A EQUAL TO C TRUE"
           ELSE
               DISPLAY "A EQUAL TO C FALSE"
           END-IF
           IF A NOT = C
               DISPLAY "A NOT = C TRUE"
           ELSE
               DISPLAY "A NOT = C FALSE"
           END-IF
           STOP RUN.
