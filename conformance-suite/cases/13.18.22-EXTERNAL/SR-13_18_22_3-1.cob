      *>--- conformance-case
      *> id: SR-13_18_22_3-1
      *> rules: [SR-13.18.22.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.22.3 SR1 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO SHARED-ITEM
           CALL "EXTSUB"
           DISPLAY SHARED-ITEM
           STOP RUN.
       END PROGRAM EXTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY SHARED-ITEM
           MOVE "WORLD" TO SHARED-ITEM
           GOBACK.
       END PROGRAM EXTSUB.
