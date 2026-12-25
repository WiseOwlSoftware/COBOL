      *>--- conformance-case
      *> id: flag_14_all_write_declarative_for_output_control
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
      *> The declarative specifies OUTPUT, and the WRITE statement has
      *> the INVALID KEY phrase. The directive is the same: the control
      *> of flag_14_all_write_declarative_for_output, which fails when
      *> the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF12C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF12C.dat"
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
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "01" TO F1-K
           WRITE F1-R INVALID KEY DISPLAY "WRONG" END-WRITE
       >>FLAG-14 ALL ON
<<         WRITE F1-R INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
