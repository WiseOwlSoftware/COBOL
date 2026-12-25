      *>--- conformance-case
      *> id: flag_14_start_without_invalid_key_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "An input-output statement that can be
      *> specified with an INVALID KEY phrase is specified without that
      *> phrase when a declarative that specifies INPUT, OUTPUT, I-O,
      *> or EXTEND is specified shall be flagged."
      *> The START statement has the INVALID KEY phrase, which runs,
      *> for the file holds no record. The directive is the same: the
      *> control of flag_14_start_without_invalid_key, which fails when
      *> the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14STAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14STAC.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN I-O F1
           MOVE "01" TO F1-K
       >>FLAG-14 I-O-DECLARATIVE ON
<<         START F1 KEY IS EQUAL TO F1-K
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
