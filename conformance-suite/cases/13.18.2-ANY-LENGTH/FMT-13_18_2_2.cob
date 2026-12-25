      *>--- conformance-case
      *> id: FMT-13_18_2_2
      *> rules: [FMT-13.18.2.2, FMT-13.16.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.2 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ANYLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC X ANY LENGTH.
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           MOVE FUNCTION LENGTH(ARG) TO RES
           GOBACK.
       END FUNCTION ANYLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ANYLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "HELLO".
       01 B PIC X(12) VALUE "ABC".
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE ANYLEN(A) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE ANYLEN(B) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINP.
