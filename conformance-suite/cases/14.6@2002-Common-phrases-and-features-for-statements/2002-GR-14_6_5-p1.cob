      *>--- conformance-case
      *> id: 2002-GR-14_6_5-p1
      *> rules: [2002-GR-14.6.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.5 p1 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 GROUP-USAGE NATIONAL.
           05 FLD-A PIC N(3) VALUE N"ABC".
           05 FLD-C PIC N(2) VALUE N"ZZ".
       01 D2 GROUP-USAGE NATIONAL.
           05 FLD-X PIC N(2) VALUE N"QQ".
           05 FLD-A PIC N(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE CORRESPONDING D1 TO D2
           IF FLD-A OF D2 = N"ABC"
               DISPLAY "A-OK"
           ELSE
               DISPLAY "A-BAD"
           END-IF
           IF FLD-X OF D2 = N"QQ"
               DISPLAY "X-OK"
           ELSE
               DISPLAY "X-BAD"
           END-IF
           STOP RUN.
