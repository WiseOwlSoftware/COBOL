      *>--- conformance-case
      *> id: merge-giving-record-below-smallest
      *> rules: [2002-SR-14.8.23.2-12, 2014-SR-14.9.23.2-12,
      *>    SR-14.9.24.3-12, 1985-SR-XI.4.1.3-11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-giving-record-below-smallest-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGIVV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGIVV.srt".
           SELECT F1 ASSIGN TO "MRGGIVV1.dat".
           SELECT F2 ASSIGN TO "MRGGIVV2.dat".
           SELECT FG ASSIGN TO "MRGGIVVg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC X(4).
       FD  F1.
       01 R1 PIC X(6).
       FD  F2.
       01 R2 PIC X(6).
       FD  FG RECORD IS VARYING IN SIZE FROM 7 TO 9.
       01 RG PIC X(9).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
