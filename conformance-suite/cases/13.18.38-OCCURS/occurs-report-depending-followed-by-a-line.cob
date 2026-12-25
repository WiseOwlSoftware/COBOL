      *>--- conformance-case
      *> id: occurs-report-depending-followed-by-a-line
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>    2002-SR-13.16.36.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-report-depending-after-a-line
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR27: a report group description entry with
      *> an OCCURS clause with a DEPENDING phrase "may be followed
      *> within that report group only by report group description
      *> entries that are subordinate to it". A second LINE entry
      *> follows the line that holds the entry.
      *> Fails if the compiler looks only at the entries of the same
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRFLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrflf.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC X OCCURS 1 TO 3 DEPENDING ON N
                       STEP 2 VALUE "A".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
