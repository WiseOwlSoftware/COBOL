      *>--- conformance-case
      *> id: 2002-GR-9_1_13-L2_1
      *> rules: [2002-GR-9.1.13-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.13 GRL2.1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIOSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D-PARA.
           DISPLAY "DECL " WS-ST.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           READ F
           DISPLAY "AFTER " WS-ST
           STOP RUN.
