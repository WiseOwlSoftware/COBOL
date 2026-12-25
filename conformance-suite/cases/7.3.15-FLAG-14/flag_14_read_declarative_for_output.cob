      *>--- conformance-case
      *> id: flag_14_read_declarative_for_output
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "A READ statement that can be specified
      *> with an AT END phrase is specified without that phrase when a
      *> declarative that specifies INPUT or I-O is specified shall be
      *> flagged."
      *> The READ statement has no AT END phrase either, but the only
      *> declarative specifies OUTPUT. The directive is the same: the
      *> control of flag_14_read_declarative_for_input, which fails
      *> when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14RDOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14RDOUT.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           WRITE F1-R FROM "R1"
           CLOSE F1
           OPEN INPUT F1
       >>FLAG-14 I-O-DECLARATIVE ON
<<         READ F1
           DISPLAY F1-R
           CLOSE F1
           STOP RUN.
