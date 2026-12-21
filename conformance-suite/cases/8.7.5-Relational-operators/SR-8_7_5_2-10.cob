      *>--- conformance-case
      *> id: SR-8_7_5_2-10
      *> rules: [SR-8.7.5.2-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR10 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEQTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-NUM PIC 9 VALUE 5.
       01 B-NUM PIC 9 VALUE 5.
       01 C-NUM PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-NUM <= B-NUM
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           IF C-NUM <= A-NUM
               DISPLAY "LT TRUE"
           ELSE
               DISPLAY "LT FALSE"
           END-IF
           IF A-NUM <= C-NUM
               DISPLAY "GT TRUE"
           ELSE
               DISPLAY "GT FALSE"
           END-IF
           STOP RUN.
