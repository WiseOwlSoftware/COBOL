      *>--- conformance-case
      *> id: pb7031_value_of_literal_and_data_name_85
      *> rules: [1985-FMT-VII.3.9.2, 1985-SR-VII.3.9.3-1,
      *>     1985-SR-VII.3.9.3-2, 1985-FMT-VII.3.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.2 and §1985:VII.3.9.3 SR1, SR2 (THE VALUE OF
      *> CLAUSE), the legal forms. File A names literal-1 and file B
      *> names data-name-1. The data name is an unsubscripted item of
      *> the Working-Storage Section (SR2) that is not USAGE INDEX and
      *> that two groups both declare, so it is qualified where
      *> qualification is necessary (SR1: "should be qualified when
      *> necessary"). Each file is written and read back. A compiler
      *> that refuses either legal form stops before the run. Expected:
      *> the record of each file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb7031ba.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "pb7031bb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           VALUE OF SUITE-LABEL-ITEM IS "pb7031ba.dat".
       01  FA-REC PIC X(6).
       FD  FB
           VALUE OF SUITE-LABEL-ITEM IS FNAME OF WS-NAMES.
       01  FB-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-NAMES.
           05  FNAME PIC X(12) VALUE "pb7031bb.dat".
       01  WS-OTHER.
           05  FNAME PIC X(12) VALUE "unused.dat  ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA FB.
           MOVE "ONEONE" TO FA-REC.
           WRITE FA-REC.
           MOVE "TWOTWO" TO FB-REC.
           WRITE FB-REC.
           CLOSE FA FB.
           OPEN INPUT FA FB.
           READ FA AT END DISPLAY "FA EMPTY".
           DISPLAY "FA " FA-REC.
           READ FB AT END DISPLAY "FB EMPTY".
           DISPLAY "FB " FB-REC.
           CLOSE FA FB.
           STOP RUN.
