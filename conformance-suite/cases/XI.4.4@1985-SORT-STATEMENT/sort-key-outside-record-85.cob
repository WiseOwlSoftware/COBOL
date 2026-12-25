      *>--- conformance-case
      *> id: sort-key-outside-record-85
      *> rules: [1985-SR-XI.4.4.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: sort-key-outside-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR4 a). The key of the marked SORT statement is
      *> described in working storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTK85W.TMP".
           SELECT IN1 ASSIGN TO "SRTK85I.DAT".
           SELECT OU1 ASSIGN TO "SRTK85O.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  K1 PIC X.
           05  K2 PIC XXX.
       FD  IN1.
       01  IR PIC X(4).
       FD  OU1.
       01  OR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  WK PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "B1AA" TO IR
           WRITE IR
           CLOSE IN1
<<         SORT SW ASCENDING KEY WK USING IN1 GIVING OU1
           DISPLAY "DONE".
           STOP RUN.
