      *>--- conformance-case
      *> id: flag_14_all_write_declarative_for_extend_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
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
      *> The program has no declarative. The directive is the same: the
      *> control of flag_14_all_write_declarative_for_extend, which
      *> fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF13C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF13C.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       PROCEDURE DIVISION.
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
