      *>--- conformance-case
      *> id: 2002-SR-8_9-T1-legal
      *> rules: [2002-SR-8.9-T1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.9 Table 1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COUNTER PIC 9(3) VALUE 2.
       01 RESULT  PIC 9(3) VALUE ZEROES.
       01 TXT     PIC X(4) VALUE "AB" & "CD".
       01  RESULT-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE RESULT = COUNTER ** 3 + 1
           MOVE RESULT TO RESULT-E
           DISPLAY RESULT-E
           DISPLAY TXT
           IF RESULT >= 9 AND RESULT <= 9
               DISPLAY "EQ"
           END-IF
           STOP RUN.
