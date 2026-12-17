      *>--- conformance-case
      *> id: 2002-GR-13_16_2_3-1
      *> rules: [2002-GR-13.16.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.2.3 GR1 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ANYLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X ANY LENGTH.
       01 LK-N PIC 9(3).
       PROCEDURE DIVISION USING LK-X RETURNING LK-N.
           DISPLAY "[" LK-X "]"
           MOVE FUNCTION LENGTH(LK-X) TO LK-N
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
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION ANYLEN(WS-A)
           DISPLAY FUNCTION ANYLEN(WS-B)
           STOP RUN.
       END PROGRAM MAINP.
