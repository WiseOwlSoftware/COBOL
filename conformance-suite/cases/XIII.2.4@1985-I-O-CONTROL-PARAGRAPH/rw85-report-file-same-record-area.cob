      *>--- conformance-case
      *> id: rw85-report-file-same-record-area
      *> rules: [1985-SR-XIII.2.4.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: rw85-report-file-clauses-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.4.3 SR2: a report file "can appear in a MULTIPLE
      *> FILE TAPE clause or in a SAME clause for which the RECORD
      *> phrase is not specified." The marked clause has the RECORD
      *> phrase. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RF02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RF02.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OTH ASSIGN TO "SE85RF02.DAT".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR PRT OTH.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  OTH.
       01  OTH-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
