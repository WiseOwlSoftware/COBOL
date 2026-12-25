      *>--- conformance-case
      *> id: strong23-external-relative-key-not-external
      *> rules: [GR-14.8.4.2-p1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the 2023 text
      *>    states the rule among its general rules of conformance",
      *>    conflict: "the RELATIVE KEY phrase of an external file and
      *>    its data item without the EXTERNAL clause"}
      *> control: strong23_external_file_status_and_relative_key
      *> source-format: fixed
      *>---
      *> §2023:14.8.4.2: "For each external file connector, the file
      *> status, linage and relative key data items shall be external
      *> data items". The file status item has the EXTERNAL clause and
      *> the relative key item has not.
      *> Fails if both marked lines are accepted in silence.
       PROGRAM-ID. S23XKA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23xka.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
<<             RELATIVE KEY IS W-RK
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
<<     01 W-RK PIC 9(4).
       01 W-ST PIC XX EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUNS"
           STOP RUN.
