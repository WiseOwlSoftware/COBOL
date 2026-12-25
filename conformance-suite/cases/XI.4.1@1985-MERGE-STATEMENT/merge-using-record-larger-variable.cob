      *>--- conformance-case
      *> id: merge-using-record-larger-variable
      *> rules: [1985-SR-XI.4.1.3-3, 2002-SR-14.8.23.2-3,
      *>    2014-SR-14.9.23.2-3, SR-14.9.24.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-using-record-larger-variable-control
      *>---
      *> The leg of §1985:XI.4.1.3 SR3, §2002:14.8.23.2 SR3,
      *> §2014:14.9.23.2 SR3, §2023:14.9.24.3 SR3: the merge file has
      *> variable-length records of at most five characters, the record
      *> of the USING file has six.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGVLU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MGVLU.srt".
           SELECT SX ASSIGN TO "MGVLUx.srt".
           SELECT F1 ASSIGN TO "MGVLU1.dat".
           SELECT F2 ASSIGN TO "MGVLU2.dat".
           SELECT FG ASSIGN TO "MGVLUg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS.
       01  SR.
           05 SK PIC 99.
           05 SV PIC X(3).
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
