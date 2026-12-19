      *>--- conformance-case
      *> id: SR-14_9_14_3-7
      *> rules: [SR-14.9.14.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.3 SR7 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP" USING WS-X
           DISPLAY WS-X
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
       SUB-PARA.
           DISPLAY "IN SUB"
           MOVE "SUBA" TO LX.
           EXIT PROGRAM.
           MOVE "SUBB" TO LX.
           DISPLAY "NOT REACHED".
       END PROGRAM SUBP.
       END PROGRAM MAINP.
