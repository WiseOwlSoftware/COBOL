      *>--- conformance-case
      *> id: c13r-record-clause-legal
      *> rules: [2002-SR-13.16.41.2-3, 2014-SR-13.18.43.2-3,
      *>     SR-13.18.43.3-4, 2002-SR-13.16.41.2-4,
      *>     2014-SR-13.18.43.2-4, SR-13.18.43.3-5,
      *>     2002-SR-13.16.41.2-6, 2014-SR-13.18.43.2-6,
      *>     SR-13.18.43.3-7, 2002-SR-13.16.41.2-7,
      *>     2014-SR-13.18.43.2-7, SR-13.18.43.3-8,
      *>     2002-SR-13.16.41.2-8, 2014-SR-13.18.43.2-8,
      *>     SR-13.18.43.3-9, 2002-SR-13.16.41.2-5,
      *>     2014-SR-13.18.43.2-5, SR-13.18.43.3-6, 1985-SR-VII.3.8.3-2,
      *>     1985-SR-VII.3.8.3-3, 1985-FMT-VII.3.8.2,
      *>     1985-SR-VII.3.8.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the RECORD clause syntax rules whose
      *> violations are the flagged tests c13r-record-*: each of those is
      *> this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rrc1.dat".
           SELECT G ASSIGN TO "c13rrc2.dat".
           SELECT K ASSIGN TO "c13rrc4.dat".
           SELECT M ASSIGN TO "c13rrc5.dat".
           SELECT P ASSIGN TO "c13rrc6.dat".
           SELECT N ASSIGN TO "c13rrc7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 4 TO 8 DEPENDING ON LN.
       01  F-1 PIC X(4).
       01  F-2 PIC X(8).
       FD  P.
       01  P-LN PIC 9(3).
       FD  N RECORD VARYING FROM 4 TO 8.
       01  N1 PIC X(4).
       01  N2 PIC X(8).
       FD  G RECORD CONTAINS 4 TO 8 CHARACTERS.
       01  G-1 PIC X(4).
       01  G-2 PIC X(8).
       FD  K RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  K-1 PIC X(8).
       FD  M RECORD CONTAINS 4 TO 8 CHARACTERS.
       01  M-1 PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
