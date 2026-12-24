      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-2
      *> rules: [2002-GR-9.1.12.6-2, 2014-GR-9.1.12.6-2]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR2 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOS42.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE42"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PARA.
           DISPLAY "DECL".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CLOSE TFILE
           DISPLAY WS-STAT
           STOP RUN.
