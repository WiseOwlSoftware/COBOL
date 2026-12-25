      *>--- conformance-case
      *> id: merge-key-described-with-occurs
      *> rules: [1985-SR-XI.4.1.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-key-described-with-occurs-control
      *>---
      *> The leg of §1985:XI.4.1.3 SR4: e) the key is described by an
      *> entry that contains an OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGKOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MGKOC.srt".
           SELECT SX ASSIGN TO "MGKOCx.srt".
           SELECT F1 ASSIGN TO "MGKOC1.dat".
           SELECT F2 ASSIGN TO "MGKOC2.dat".
           SELECT FG ASSIGN TO "MGKOCg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9 OCCURS 2 TIMES.
           05 SV PIC 9(4).
       SD  SX.
       01  XR PIC X(6).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(5).
       FD  FG.
       01  RG PIC X(6).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
