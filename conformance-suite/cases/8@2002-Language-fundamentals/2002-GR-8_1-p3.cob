      *>--- conformance-case
      *> id: 2002-GR-8_1-p3
      *> rules: [2002-GR-8.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE ZERO.
       01 B PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           COMPUTE A = (2 + 3) * 4 - 6 / 2 ** 1.
           DISPLAY A.
           IF A > 10 AND A < 20 AND A = 17
               DISPLAY "OK1"
           END-IF.
           DISPLAY B(3:4).
           DISPLAY "X" , "Y" ; "Z".
           STOP RUN.
