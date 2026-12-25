      *>--- conformance-case
      *> id: merge-key-beyond-minimum-record
      *> rules: [1985-SR-XI.4.1.3-4, 2002-SR-14.8.23.2-4,
      *>    2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-key-beyond-minimum-record-control
      *>---
      *> §1985:XI.4.1.3 SR4 (§2023:14.9.24.3 SR4 g): the key data items
      *> are contained within the first x characters of the record,
      *> where x is the minimum record size of the sort-merge file. x
      *> is 4, and SK has the characters 4 and 5: it begins inside the
      *> minimum and ends beyond it. In the control it has 3 and 4. A
      *> compiler that compares the place where a key begins accepts
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGKMIN.srt".
           SELECT F1 ASSIGN TO "MRGKMIN1.dat".
           SELECT F2 ASSIGN TO "MRGKMIN2.dat".
           SELECT FG ASSIGN TO "MRGKMINg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  SR-S.
           05 SS PIC X(4).
       01  SR.
           05 SV PIC X(3).
           05 SK PIC 99.
           05 FILLER PIC X(3).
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
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
