      *>--- conformance-case
      *> id: flag_14_write_to_a_sequential_file
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "An input-output statement that can be
      *> specified with an INVALID KEY phrase is specified without that
      *> phrase when a declarative that specifies INPUT, OUTPUT, I-O,
      *> or EXTEND is specified shall be flagged."
      *> The WRITE statement of a sequential file cannot have the
      *> phrase (§2023:14.9.51.2, format 1). The directive is the same:
      *> the control of flag_14_write_to_an_indexed_file, which fails
      *> when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14WSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14WSEQ.dat"
               ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL.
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
