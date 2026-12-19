      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-3
      *> rules: [2002-SR-8.4.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.2 SR3 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "SUBPROG"
           CALL "INNERPRG"
           DISPLAY "MAIN END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPRG.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER CALLS SUBPROG"
           CALL "SUBPROG"
           EXIT PROGRAM.
       END PROGRAM INNERPRG.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "SUBPROG CALL " CNT-E
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
