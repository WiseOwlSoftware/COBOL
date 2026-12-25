      *>--- conformance-case
      *> id: flag_14_all_read_without_invalid_key_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." d: a
      *> statement that can be specified with an INVALID KEY phrase and
      *> "is specified without that phrase when a declarative that
      *> specifies INPUT, OUTPUT, I-O, or EXTEND is specified shall be
      *> flagged". A READ statement without its AT END phrase is
      *> flagged "when a declarative that specifies INPUT or I-O is
      *> specified".
      *> The READ statement has the INVALID KEY phrase. The directive
      *> is the same: the control of
      *> flag_14_all_read_without_invalid_key, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF11C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF11C.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "01" TO F1-K
       >>FLAG-14 ALL ON
<<         READ F1 INVALID KEY DISPLAY "INVALID" END-READ
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
