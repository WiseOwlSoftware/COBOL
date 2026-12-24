      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-3
      *> rules: [2002-GR-9.1.12.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.1 GR1: "I-O status = 00. The input-output
      *> statement is successfully executed and no further information
      *> is available concerning the input-output operation."
      *> OPEN, WRITE, CLOSE and READ of a sequential file each set it,
      *> and the record read is the one written.
      *> Fails if one of the statements sets another status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS34.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOS34DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           DISPLAY "OPEN " WS-FS
           MOVE "RECORD-ONE" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " WS-FS
           CLOSE F
           DISPLAY "CLOSE " WS-FS
           OPEN INPUT F
           MOVE SPACES TO F-REC
           READ F
           DISPLAY "READ " WS-FS
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
