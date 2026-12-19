      *>--- conformance-case
      *> id: 2002-GR-14_5_4-2
      *> rules: [2002-GR-14.5.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 R PIC 9.
       01 W PIC X(3) VALUE "abc".
       01  R-E PIC X.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               COMPUTE R = FUNCTION MOD(I 2) + FUNCTION MAX(I 2)
               MOVE R TO R-E
               DISPLAY R-E
           END-PERFORM
           DISPLAY FUNCTION UPPER-CASE(W)
           MOVE "xyz" TO W
           DISPLAY FUNCTION UPPER-CASE(W)
           STOP RUN.
