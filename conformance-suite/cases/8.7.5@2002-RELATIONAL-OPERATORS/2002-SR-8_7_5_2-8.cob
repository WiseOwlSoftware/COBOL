      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-8
      *> rules: [2002-SR-8.7.5.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR8 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 5.
       01 C PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A <= B
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           IF C <= A
               DISPLAY "LT TRUE"
           ELSE
               DISPLAY "LT FALSE"
           END-IF
           IF A <= C
               DISPLAY "GT TRUE"
           ELSE
               DISPLAY "GT FALSE"
           END-IF
           IF A IS LESS THAN OR EQUAL TO B
               DISPLAY "LONG EQ TRUE"
           ELSE
               DISPLAY "LONG EQ FALSE"
           END-IF
           STOP RUN.
