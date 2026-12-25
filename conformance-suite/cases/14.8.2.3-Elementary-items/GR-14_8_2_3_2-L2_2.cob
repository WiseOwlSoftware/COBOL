      *>--- conformance-case
      *> id: GR-14_8_2_3_2-L2_2
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 GRL2.2 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
           MOVE FUNCTION LENGTH(P) TO R
           GOBACK.
       END FUNCTION FLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(7) VALUE "ABCDEFG".
       01 B PIC X(3) VALUE "XYZ".
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FLEN(A) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FLEN(B) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINP.
