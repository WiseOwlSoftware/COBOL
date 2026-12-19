      *>--- conformance-case
      *> id: SR-13_18_2_3-1
      *> rules: [SR-13.18.2.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.2.3 SR1 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ANYLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LNK-ARG PIC X ANY LENGTH.
       01 LNK-RES PIC 9(4).
       PROCEDURE DIVISION USING LNK-ARG RETURNING LNK-RES.
           MOVE FUNCTION LENGTH(LNK-ARG) TO LNK-RES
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
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(7) VALUE "ABCDEFG".
       01 WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE ANYLEN(WS-A) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE ANYLEN(WS-B) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       END PROGRAM MAINP.
