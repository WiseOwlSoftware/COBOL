      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-5-4
      *> rules: [2014-SR-14.9.39.2-5, SR-14.9.43.3-5,
      *>    2002-SR-14.8.39.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_39_2-5-4-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR5 (§2014:14.9.39.2 SR5, §2002:14.8.39.2 SR4):
      *> "Identifier-3 shall not reference an edited data item". E is
      *> national-edited. Fails if only the alphanumeric-edited and the
      *> numeric-edited categories are known as edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(5).
       01 E PIC NBN.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING N"AB" DELIMITED BY SIZE INTO E.
           DISPLAY "DONE".
           STOP RUN.
