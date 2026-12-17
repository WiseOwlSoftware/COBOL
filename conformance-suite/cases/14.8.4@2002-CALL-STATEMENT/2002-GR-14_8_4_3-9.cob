      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-9
      *> rules: [2002-GR-14.8.4.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR9 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "AAAAA".
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-X
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(5).
       PROCEDURE DIVISION USING LK-X.
           MOVE "BBBBB" TO LK-X
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
