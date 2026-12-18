      *>--- conformance-case
      *> id: 2002-SR-13_16_20_2-1
      *> rules: [2002-SR-13.16.20.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR1 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SHARED-TXT PIC X(5).
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO SHARED-TXT
           CALL "EXTSUB"
           DISPLAY SHARED-TXT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SHARED-TXT PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY SHARED-TXT
           MOVE "VWXYZ" TO SHARED-TXT
           EXIT PROGRAM.
       END PROGRAM EXTSUB.
       END PROGRAM EXTMAIN.
