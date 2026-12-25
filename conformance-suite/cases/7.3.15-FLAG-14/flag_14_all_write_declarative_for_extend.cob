      *>--- conformance-case
      *> id: flag_14_all_write_declarative_for_extend
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_write_declarative_for_extend_control
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." d: a
      *> statement that can be specified with an INVALID KEY phrase and
      *> "is specified without that phrase when a declarative that
      *> specifies INPUT, OUTPUT, I-O, or EXTEND is specified shall be
      *> flagged". A READ statement without its AT END phrase is
      *> flagged "when a declarative that specifies INPUT or I-O is
      *> specified".
      *> The declarative specifies EXTEND, and the WRITE statement has
      *> no INVALID KEY phrase. The control,
      *> flag_14_all_write_declarative_for_extend_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF13.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN EXTEND F1
           MOVE "01" TO F1-K
       >>FLAG-14 ALL ON
<<         WRITE F1-R
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
