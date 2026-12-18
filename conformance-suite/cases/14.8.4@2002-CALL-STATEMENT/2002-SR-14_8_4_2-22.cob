      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-22
      *> rules: [2002-SR-14.8.4.2-22]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR22 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-G.
          05 WS-G1 PIC X(2) VALUE "AB".
          05 WS-G2 PIC X(3) VALUE "CDE".
       PROCEDURE DIVISION.
           CALL "SUBPRG" USING BY REFERENCE WS-A
                                BY REFERENCE WS-G
           DISPLAY WS-A
           DISPLAY WS-G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC X(5).
       01 LK-G PIC X(5).
       PROCEDURE DIVISION USING LK-A LK-G.
           DISPLAY LK-A
           DISPLAY LK-G
           MOVE "WORLD" TO LK-A
           MOVE "VWXYZ" TO LK-G
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
