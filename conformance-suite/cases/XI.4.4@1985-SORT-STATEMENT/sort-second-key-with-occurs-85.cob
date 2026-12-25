      *>--- conformance-case
      *> id: sort-second-key-with-occurs-85
      *> rules: [1985-SR-XI.4.4.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: sort-key-with-occurs-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR4 e): "None of the data items identified by
      *> key data-names can be described by an entry which either
      *> contains an OCCURS clause" or is subordinate to one. The first
      *> key, CNT, complies; the second, KE, has an OCCURS clause. As in
      *> sort-key-with-occurs-85 a key without a subscript breaks the
      *> rule on subscripts as well, and no program breaks this rule
      *> alone.
      *> Fails if a compiler checks the first key only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKOC.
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
           05  CNT PIC 9.
           05  KE PIC X OCCURS 3 TIMES.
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
<<         SORT SW ASCENDING KEY CNT KE
               USING IN1 GIVING OU1
           DISPLAY "DONE".
           STOP RUN.
