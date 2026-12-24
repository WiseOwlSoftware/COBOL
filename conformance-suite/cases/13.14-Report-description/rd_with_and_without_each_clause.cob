      *>--- conformance-case
      *> id: rd_with_and_without_each_clause
      *> rules: [FMT-13.14.2, DOC-A.4.11-6]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.14.2: RD report-name-1 [ IS GLOBAL ] [ code-clause ]
      *> [ control-clause ] [ page-clause ] . R1 has every clause and
      *> R2 none. LINE-COUNTER is the line of the last line printed.
      *> What each clause does to it:
      *> PAGE: the first detail of R1 is on line 3, FIRST DETAIL. R2
      *>   is not divided into pages, so its first line is 0 + 1.
      *> GLOBAL: the contained program INNER generates the second
      *>   detail and reads LINE-COUNTER, 4.
      *> CONTROL: the third GENERATE finds a new W-C, so the control
      *>   footing is on line 4 + 2 and the detail on line 7.
      *> PAGE: the fourth is on line 8, LAST DETAIL. The fifth does
      *>   not fit: it is on line 3 of page 2.
      *> CODE: its characters are "not included in the descriptions
      *>   of the lines in the report" (§2023:13.18.12.4 GR2), and
      *>   what the file holds is the implementor's.
      *> Fails if a clause or its absence is refused, and if GLOBAL,
      *> CONTROL or PAGE is taken without its effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFORM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDFORM1.TXT".
           SELECT F2 ASSIGN TO "RDFORM2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL REPORT IS R1.
       FD  F2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  W-C PIC X VALUE "A".
       01  W-N PIC 9 VALUE 1.
       01  E-L PIC Z9.
       01  E-P PIC Z9.
       REPORT SECTION.
       RD  R1 IS GLOBAL
           CODE "K"
           CONTROL IS W-C
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE W-N.
       01  TYPE CONTROL FOOTING W-C LINE PLUS 2.
           02  COLUMN 1 PIC X(5) VALUE "TOTAL".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           INITIATE R1 R2.
           GENERATE D1.
           PERFORM SHOW-1.
           CALL "INNER".
           MOVE "B" TO W-C.
           GENERATE D1.
           PERFORM SHOW-1.
           GENERATE D1.
           PERFORM SHOW-1.
           GENERATE D1.
           PERFORM SHOW-1.
           GENERATE D2.
           GENERATE D2.
           MOVE LINE-COUNTER OF R2 TO E-L.
           DISPLAY "R2 LINE " E-L.
           TERMINATE R1 R2.
           CLOSE F1 F2.
           STOP RUN.
       SHOW-1.
           MOVE LINE-COUNTER OF R1 TO E-L.
           MOVE PAGE-COUNTER OF R1 TO E-P.
           DISPLAY "R1 LINE " E-L " PAGE " E-P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E-I PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO E-I.
           DISPLAY "INNER LINE " E-I.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM RDFORM.
