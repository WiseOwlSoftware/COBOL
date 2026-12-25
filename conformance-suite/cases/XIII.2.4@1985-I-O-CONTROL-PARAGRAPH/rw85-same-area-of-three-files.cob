      *>--- conformance-case
      *> id: rw85-same-area-of-three-files
      *> rules: [1985-FMT-XIII.2.4.2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.4.2: SAME AREA FOR file-name-1 { file-name-2 }
      *> ... names three report files, two of them after the first. One
      *> of the files is open at a time, and each has its report. Fails
      *> if the clause is refused with a third name, or if a report is
      *> lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AS03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-1 ASSIGN TO "SE85AS31.TXT".
           SELECT PRT-2 ASSIGN TO "SE85AS32.TXT".
           SELECT PRT-3 ASSIGN TO "SE85AS33.TXT".
       I-O-CONTROL.
           SAME AREA FOR PRT-1 PRT-2 PRT-3.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-1 REPORT IS R1.
       FD  PRT-2 REPORT IS R2.
       FD  PRT-3 REPORT IS R3.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 3.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "1".
       RD  R2 PAGE LIMIT 20 LINES FIRST DETAIL 4.
       01  DE-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "2".
       RD  R3 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DE-3 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "3".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT-1.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           DISPLAY "REPORT 1 LINE " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT-1.
           OPEN OUTPUT PRT-2.
           INITIATE R2.
           GENERATE DE-2.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           DISPLAY "REPORT 2 LINE " WS-LC-X.
           TERMINATE R2.
           CLOSE PRT-2.
           OPEN OUTPUT PRT-3.
           INITIATE R3.
           GENERATE DE-3.
           MOVE LINE-COUNTER OF R3 TO WS-LC.
           DISPLAY "REPORT 3 LINE " WS-LC-X.
           TERMINATE R3.
           CLOSE PRT-3.
           STOP RUN.
