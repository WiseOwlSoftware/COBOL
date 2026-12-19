      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_4
      *> rules: [2002-SR-8.3.1.1.1-L3.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SRL3.4 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP"
           CALL "SUBP"
           CANCEL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
