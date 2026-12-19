      *>--- conformance-case
      *> id: 2002-SR-13_16_2_2-1
      *> rules: [2002-SR-13.16.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.2.2 SR1 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           CALL "INNER" USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01  N-E PIC Z9.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE FUNCTION LENGTH(P) TO N
           DISPLAY P
           MOVE N TO N-E
           DISPLAY N-E
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
