      *>--- conformance-case
      *> id: flag_14_write_to_an_indexed_file
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_write_to_a_sequential_file
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "An input-output statement that can be
      *> specified with an INVALID KEY phrase is specified without that
      *> phrase when a declarative that specifies INPUT, OUTPUT, I-O,
      *> or EXTEND is specified shall be flagged."
      *> The WRITE statement of an indexed file can have the phrase.
      *> The control, flag_14_write_to_a_sequential_file, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every WRITE
      *> statement without the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14WIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14WIDX.dat"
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
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "01" TO F1-K
       >>FLAG-14 I-O-DECLARATIVE ON
<<         WRITE F1-R
           CLOSE F1
           MOVE SPACES TO F1-R
           OPEN INPUT F1
           READ F1 AT END DISPLAY "NONE" END-READ
           DISPLAY F1-R
           CLOSE F1
           STOP RUN.
