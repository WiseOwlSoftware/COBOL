      *>--- conformance-case
      *> id: flag_14_read_declarative_by_open_mode
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_read_declarative_by_open_mode_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "A READ statement that can be specified
      *> with an AT END phrase is specified without that phrase when a
      *> declarative that specifies INPUT or I-O is specified shall be
      *> flagged." One declarative of the program is for a file, F2, and
      *> one for INPUT. In the control, both declaratives are for files,
      *> and the one of F1 runs.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags the statement as
      *> soon as the program has any declarative for files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F4R-1.dat".
           SELECT F2 ASSIGN TO "M103F4R-2.dat".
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
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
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
