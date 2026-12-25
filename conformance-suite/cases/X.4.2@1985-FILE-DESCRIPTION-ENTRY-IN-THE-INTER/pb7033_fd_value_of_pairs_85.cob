      *>--- conformance-case
      *> id: pb7033_fd_value_of_pairs_85
      *> rules: [1985-FMT-X.4.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.2 prints the VALUE OF clause as VALUE OF followed
      *> by a repeated group of implementor-name-1, the word IS and a
      *> data-name or literal: the group may stand more than once. The
      *> clause of FXV writes the group twice, with two names of the
      *> implementor's. The program writes the record "pairs" and
      *> reads it back.
      *> The legs fail if the repeated group is refused or the record
      *> read differs from the record written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-VP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FXV ASSIGN TO "PB7033VP".
       DATA DIVISION.
       FILE SECTION.
       FD  FXV
           VALUE OF SUITE-LABEL-ITEM IS "PB7033VP"
               SUITE-LABEL-ITEM-2 IS "01".
       01  RECV PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT FXV.
           MOVE "pairs" TO RECV.
           WRITE RECV.
           CLOSE FXV.
           OPEN INPUT FXV.
           READ FXV AT END MOVE "EOF  " TO RECV.
           DISPLAY RECV.
           CLOSE FXV.
           STOP RUN.
