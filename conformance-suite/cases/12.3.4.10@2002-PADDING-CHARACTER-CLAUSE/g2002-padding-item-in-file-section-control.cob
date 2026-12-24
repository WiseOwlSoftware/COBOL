      *>--- conformance-case
      *> id: g2002-padding-item-in-file-section-control
      *> rules: [2002-SR-12.3.4.10.2-3]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of g2002-padding-item-in-file-section:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-ONE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC. 05 PAD-F PIC X. 05 FILLER PIC X(9).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
