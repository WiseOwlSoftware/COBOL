      *>--- conformance-case
      *> id: 2002-GR-9_1_12_9-1
      *> rules: [2002-GR-9.1.12.6-7, 2014-GR-9.1.12.6-7]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.6 7) (§2014:9.1.12.6 7)): I-O status = 47, a READ
      *> of a file that is not open in the input or I-O mode. After the
      *> USE procedure of a fatal condition the implementor may continue
      *> or end the run unit (§2002:9.1.12), so the procedure ends with
      *> RESUME AT NEXT STATEMENT, whose transfer of control
      *> §2002:14.8.31.3 GR2 defines. A compiler with another status for
      *> the closed file prints it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST9X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "IOST9X.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           READ F1
           END-READ
           DISPLAY WS-STAT
           STOP RUN.
