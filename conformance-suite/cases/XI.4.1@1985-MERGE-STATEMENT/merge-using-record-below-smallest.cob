      *>--- conformance-case
      *> id: merge-using-record-below-smallest
      *> rules: [2002-SR-14.8.23.2-3, 2014-SR-14.9.23.2-3,
      *>    SR-14.9.24.3-3, 1985-SR-XI.4.1.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-using-record-below-smallest-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGVAR.srt".
           SELECT F1 ASSIGN TO "MRGVAR1.dat".
           SELECT F2 ASSIGN TO "MRGVAR2.dat".
           SELECT FG ASSIGN TO "MRGVARg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01 SR.
          05 SK PIC XX.
          05 SV PIC X(4).
       FD  F1.
       01 R1 PIC X(6).
       FD  F2.
       01 R2 PIC X(3).
       FD  FG.
       01 RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
