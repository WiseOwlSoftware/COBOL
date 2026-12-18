      *>--- conformance-case
      *> id: 2002-GR-B_2-20
      *> rules: [2002-GR-B.2-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.2 GR20 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR20W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
           IF P = Q
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           IF P = NULL
               DISPLAY "P NULL"
           ELSE
               DISPLAY "P NOT NULL"
           END-IF
           STOP RUN.
