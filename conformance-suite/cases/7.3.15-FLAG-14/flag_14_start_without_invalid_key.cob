      *>--- conformance-case
      *> id: flag_14_start_without_invalid_key
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_start_without_invalid_key_control
      *> requires: [A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 d: "An input-output statement that can be
      *> specified with an INVALID KEY phrase is specified without that
      *> phrase when a declarative that specifies INPUT, OUTPUT, I-O,
      *> or EXTEND is specified shall be flagged."
      *> The START statement has no INVALID KEY phrase, and the
      *> declarative of its open mode runs, for the file holds no
      *> record. The control,
      *> flag_14_start_without_invalid_key_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that looks at READ and
      *> WRITE alone, or that flags every such statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F14STA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F14STA.dat"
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
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
