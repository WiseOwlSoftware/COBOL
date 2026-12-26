      *>--- conformance-case
      *> id: occurs-report-depending-entry-after-subordinates
      *> rules: [SR-13.18.38.3-27, 2014-SR-13.18.38.2-27,
      *>    2002-SR-13.16.36.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-report-depending-entry-after-subordinates-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR27: a report group description entry with
      *> an OCCURS clause with a DEPENDING phrase "may be followed
      *> within that report group only by report group description
      *> entries that are subordinate to it". The first COLUMN entry
      *> is subordinate to it, the second is not.
      *> Fails if the compiler looks only at the entry that stands
      *> directly after the one with the DEPENDING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRFSB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ocrfsb.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE LINE PLUS 1.
<<         05  OCCURS 1 TO 3 TIMES DEPENDING ON N.
               10  COLUMN PLUS 2 PIC X VALUE "A".
           05  COLUMN 30 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
