      *>--- conformance-case
      *> id: SR-8_3_3_2_3-6
      *> rules: [SR-8.3.3.2.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.2.3 SR6 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8) VALUE SPACES.
       01 N PIC 9(2) VALUE 0.
       01 M PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
           STRING X"4142" X"4344" DELIMITED BY SIZE INTO W
           END-STRING
           MOVE FUNCTION LENGTH(X"41424344") TO N
           MOVE FUNCTION LENGTH(X"4142") TO M
           IF W(1:N) = X"41424344"
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           IF N = 2 * M
               DISPLAY "LEN OK"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           STOP RUN.
