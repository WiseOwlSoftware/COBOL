      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-3
      *> rules: [2002-GR-9.1.12.6-3, 2014-GR-9.1.12.6-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T43.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "T43DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           MOVE "BBBBBBBBBB" TO F-REC
           REWRITE F-REC
           DISPLAY WS-STAT
           READ F
           MOVE "CCCCCCCCCC" TO F-REC
           REWRITE F-REC
           DISPLAY WS-STAT
           CLOSE F
           STOP RUN.
