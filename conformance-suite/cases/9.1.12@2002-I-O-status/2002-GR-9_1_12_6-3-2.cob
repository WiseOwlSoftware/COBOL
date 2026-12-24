      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-3-2
      *> rules: [2002-GR-9.1.12.6-3, 2014-GR-9.1.12.6-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-31, A.3-32, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.6 GR3 DELETE limb: relative file, sequential access,
      *> DELETE not preceded by a successful READ -> 43; after READ -> 00.
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "gr91263.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE "AAAA" TO RREC
           WRITE RREC
           MOVE "BBBB" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN I-O RFILE
           DELETE RFILE
           DISPLAY "NOREAD=" WS-STAT
           READ RFILE
           DELETE RFILE
           DISPLAY "AFTERREAD=" WS-STAT
           CLOSE RFILE
           STOP RUN.
