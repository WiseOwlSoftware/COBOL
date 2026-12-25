*>--- conformance-case
*> id: pb177-control-variable-length-group-ok
*> rules: [2014-SR-13.18.16.2-7, SR-13.18.16.3-7]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of pb177-control-variable-length-group:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N5-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB177N5-C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CG.
          05 CT PIC X.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS CG
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           GOBACK.
