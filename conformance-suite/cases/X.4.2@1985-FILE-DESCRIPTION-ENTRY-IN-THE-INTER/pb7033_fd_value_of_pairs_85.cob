      *>--- conformance-case
      *> id: pb7033_fd_value_of_pairs_85
      *> rules: [1985-FMT-X.4.2.2]
      *> accept: [85]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: the second pair names VERSION-ID, and which
      *> implementor-names a VALUE OF clause has is the implementor's
      *> (§1985:VII.3.9.2, implementor-name-1).
      *> §1985:X.4.2.2 prints the VALUE OF clause as VALUE OF followed
      *> by a repeated group of implementor-name-1, the word IS and a
      *> data-name or literal: the group may stand more than once. The
      *> first pair names the file with FILE-ID, the second names an
      *> implementor-defined label field, whose meaning the standard
      *> leaves to the implementor (§1985:VII.3.9.4). The program writes
      *> the record "pairs" and reads it back.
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
           VALUE OF FILE-ID IS "PB7033VP" VERSION-ID IS "01".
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
