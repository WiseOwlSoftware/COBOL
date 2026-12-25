      *>--- conformance-case
      *> id: c13d-report-file-open-input
      *> rules: [SR-13.18.46.3-3, 2014-SR-13.18.46.2-3,
      *>     2002-SR-13.16.44.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-report-file-open-input-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR3: a file with a REPORT clause shall be
      *> referenced in the procedure division only by USE, CLOSE, OPEN
      *> OUTPUT or EXTEND (at 2023 also a PERFORM WHEN phrase). OPEN
      *> INPUT is none of these.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D533.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d533.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         OPEN INPUT PRT
           CLOSE PRT
           DISPLAY "OK"
           STOP RUN.
