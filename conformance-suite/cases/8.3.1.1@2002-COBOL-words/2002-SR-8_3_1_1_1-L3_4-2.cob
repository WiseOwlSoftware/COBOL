      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_4-2
      *> rules: [2002-SR-8.3.1.1.1-L3.4, 2014-SR-8.3.1.1.1-L3.4,
      *>    2014-SR-8.3.1.1.1-p13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SRL3.4 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> CANCEL names the externalized name of an outermost program
      *> whose PROGRAM-ID has an AS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBX"
           CALL "SUBX"
           CANCEL "SUBX"
           CALL "SUBX"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP AS "SUBX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO CNT
           DISPLAY "CNT=" CNT
           GOBACK.
       END PROGRAM SUBP.
