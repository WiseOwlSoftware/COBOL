      *>--- conformance-case
      *> id: g85-padding-item-in-report-section
      *> rules: [1985-SR-VII.2.7.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-padding-item-in-report-section-control
      *> requires: [A.4.11, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.3 SR3 - "must not be defined in the Communication
      *> Section, the File Section, or the Report Section": PAD-R is
      *> defined in the Report Section. No program breaks this part
      *> alone: an entry of the Report Section can be referenced only
      *> where it defines a sum counter, which is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-R.
           SELECT RPT-FILE ASSIGN TO "PADRPT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 PAD-R COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
