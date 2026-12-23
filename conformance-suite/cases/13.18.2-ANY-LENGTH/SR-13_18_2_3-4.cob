      *>--- conformance-case
      *> id: SR-13_18_2_3-4
      *> rules: [SR-13.18.2.3-4, 2014-SR-13.18.2.2-4,
      *>    2014-SR-13.18.2.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR4 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * FUNCTION WITH AN ANY LENGTH FORMAL PARAMETER BY REFERENCE
       IDENTIFICATION DIVISION.
       FUNCTION-ID. STRLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-STR PIC X ANY LENGTH.
       01 LS-LEN PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LS-STR
           RETURNING LS-LEN.
           MOVE FUNCTION LENGTH(LS-STR) TO LS-LEN
           GOBACK.
       END FUNCTION STRLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION STRLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(12) VALUE "ABCDEFGHIJKL".
       01 WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE STRLEN(WS-A) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE STRLEN(WS-B) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       END PROGRAM MAINPROG.
