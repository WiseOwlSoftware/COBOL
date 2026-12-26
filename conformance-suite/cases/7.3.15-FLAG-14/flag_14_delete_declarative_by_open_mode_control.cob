      *>--- conformance-case
      *> id: flag_14_delete_declarative_by_open_mode_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "An input-output statement that can be
      *> specified with an INVALID KEY phrase is specified without that
      *> phrase when a declarative that specifies INPUT, OUTPUT, I-O, or
      *> EXTEND is specified shall be flagged." Here both declaratives
      *> are for files, and the one of F1 runs. The directive is the
      *> same: the control of flag_14_delete_declarative_by_open_mode,
      *> which fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4DC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F4DC-1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS F1-K.
           SELECT F2 ASSIGN TO "M103F4DC-2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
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
           OPEN I-O F1
           MOVE "01" TO F1-K
       >>FLAG-14 I-O-DECLARATIVE ON
<<         DELETE F1 RECORD
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
