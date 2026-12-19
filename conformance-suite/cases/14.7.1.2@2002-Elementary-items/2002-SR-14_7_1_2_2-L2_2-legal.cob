      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-L2_2-legal
      *> rules: [2002-SR-14.7.1.2.2-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.2 SRL2.2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ARGLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       01 R PIC 9(4).
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE FUNCTION LENGTH(P) TO R
           GOBACK.
       END FUNCTION ARGLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ARGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 B PIC X(7) VALUE "ABCDEFG".
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ARGLEN(A) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION ARGLEN(B) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINP.
