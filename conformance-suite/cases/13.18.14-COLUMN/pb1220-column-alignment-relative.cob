*>--- conformance-case
*> id: pb1220-column-alignment-relative
*> rules: [SR-13.18.14.3-9, 2014-SR-13.18.14.2-9,
*>    2002-SR-13.16.14.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1220-column-alignment-relative-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.14.3 SR9: "If LEFT, CENTER, or RIGHT is specified, all
      *> the operands shall be absolute." (§2002:13.16.14.2 SR9 and
      *> §2014:13.18.14.2 SR9 say the same.)
      *> RIGHT is specified with a relative operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1220NR.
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
             03 COLUMN RIGHT PLUS 5 PIC XXX VALUE "RRR". *> <<
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
