      *>--- conformance-case
      *> id: merge-in-declaratives
      *> rules: [1985-SR-XI.4.1.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-in-declaratives-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGDECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGDECL.srt".
           SELECT F1 ASSIGN TO "MRGDECL1.dat".
           SELECT F2 ASSIGN TO "MRGDECL2.dat".
           SELECT FG ASSIGN TO "MRGDECLg.dat".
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
       FD  FG.
       01 RG PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           DISPLAY "M".
           DISPLAY "DONE".
           STOP RUN.
