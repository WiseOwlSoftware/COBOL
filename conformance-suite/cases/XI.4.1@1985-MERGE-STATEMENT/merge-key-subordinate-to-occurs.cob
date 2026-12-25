      *>--- conformance-case
      *> id: merge-key-subordinate-to-occurs
      *> rules: [1985-SR-XI.4.1.3-4, 2002-SR-14.8.23.2-4,
      *>    2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-key-subordinate-to-occurs-control
      *>---
      *> §2023:14.9.24.3 SR4 f), §1985:XI.4.1.3 SR4: "None of the data
      *> items identified by key data-names" may be one with an OCCURS
      *> clause or subordinate to an entry that has one. The first key,
      *> SV, complies; the second, SK, is subordinate to the table G. A
      *> compiler that looks at the first key data-name alone accepts
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKOCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGKOCC.srt".
           SELECT F1 ASSIGN TO "MRGKOCC1.dat".
           SELECT F2 ASSIGN TO "MRGKOCC2.dat".
           SELECT FG ASSIGN TO "MRGKOCCg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 G OCCURS 2 TIMES.
              10 SK PIC 9.
           05 SV PIC 9(6).
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       FD  FG.
       01  RG PIC X(8).
       WORKING-STORAGE SECTION.
       01 WK PIC 9.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SV SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
