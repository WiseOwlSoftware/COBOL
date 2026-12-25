      *>--- conformance-case
      *> id: merge-giving-record-larger-variable
      *> rules: [1985-SR-XI.4.1.3-11, 2002-SR-14.8.23.2-12,
      *>    2014-SR-14.9.23.2-12, SR-14.9.24.3-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-giving-record-larger-variable-control
      *>---
      *> The leg of §1985:XI.4.1.3 SR11, §2002:14.8.23.2 SR12,
      *> §2014:14.9.23.2 SR12, §2023:14.9.24.3 SR12: the GIVING file
      *> has variable-length records of at most five characters, the
      *> merge record has six.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGVLG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MGVLG.srt".
           SELECT SX ASSIGN TO "MGVLGx.srt".
           SELECT F1 ASSIGN TO "MGVLG1.dat".
           SELECT F2 ASSIGN TO "MGVLG2.dat".
           SELECT FG ASSIGN TO "MGVLGg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 99.
           05 SV PIC X(4).
       SD  SX.
       01  XR PIC X(6).
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       FD  FG
           RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS.
       01  RG PIC X(5).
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
