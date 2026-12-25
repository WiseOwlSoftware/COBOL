      *>--- conformance-case
      *> id: flag_14_read_declarative_for_input
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_read_declarative_for_output
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "A READ statement that can be specified
      *> with an AT END phrase is specified without that phrase when a
      *> declarative that specifies INPUT or I-O is specified shall be
      *> flagged."
      *> The READ statement has no AT END phrase, and the declarative
      *> specifies INPUT. The control,
      *> flag_14_read_declarative_for_output, has the same directive,
      *> and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that takes a declarative of
      *> any open mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14RDIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14RDIN.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(2).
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
           WRITE F1-R FROM "R1"
           CLOSE F1
           OPEN INPUT F1
       >>FLAG-14 I-O-DECLARATIVE ON
<<         READ F1
           DISPLAY F1-R
           CLOSE F1
           STOP RUN.
