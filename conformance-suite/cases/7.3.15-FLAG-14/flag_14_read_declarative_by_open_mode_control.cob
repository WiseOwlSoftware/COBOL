      *>--- conformance-case
      *> id: flag_14_read_declarative_by_open_mode_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "A READ statement that can be specified
      *> with an AT END phrase is specified without that phrase when a
      *> declarative that specifies INPUT or I-O is specified shall be
      *> flagged." Here both declaratives are for files, and the one of
      *> F1 runs. The directive is the same: the control of
      *> flag_14_read_declarative_by_open_mode, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F4RC-1.dat".
           SELECT F2 ASSIGN TO "M103F4RC-2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(2).
       FD F2.
       01 F2-R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           DISPLAY "DECLARATIVE OF F2".
       D1-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
       >>FLAG-14 I-O-DECLARATIVE ON
<<         READ F1
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
