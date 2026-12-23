      *>--- conformance-case
      *> id: GR-14_9_49_4-4
      *> rules: [GR-14.9.49.4-4, 2014-GR-14.9.45.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.4 GR4 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "INFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE IS GLOBAL.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OUTER-ERR SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INFILE.
       OUTER-ERR-PARA.
           DISPLAY "OUTER-DECL".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "INNER1"
           CALL "INNER2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       INNER1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INFILE.
       INNER1-ERR-PARA.
           DISPLAY "INNER1-DECL".
       END DECLARATIVES.
       I1-MAIN SECTION.
       I1-PARA.
           READ INFILE
           DISPLAY "INNER1-DONE"
           GOBACK.
       END PROGRAM INNER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
       I2-PARA.
           READ INFILE
           DISPLAY "INNER2-DONE"
           GOBACK.
       END PROGRAM INNER2.
       END PROGRAM OUTERP.
