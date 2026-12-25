*>--- conformance-case
*> id: pb1220-column-alignment-relative-ok
*> rules: [SR-13.18.14.3-9, 2014-SR-13.18.14.2-9,
*>    2002-SR-13.16.14.2-9]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1220-column-alignment-relative: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2DE92FD61.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1220-rel.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "A".
             03 COLUMN PLUS 5 PIC XXX VALUE "RRR".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
