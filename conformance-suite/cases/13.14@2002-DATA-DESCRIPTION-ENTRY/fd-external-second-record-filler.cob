      *>--- conformance-case
      *> id: fd-external-second-record-filler
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-external-second-record-filler-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR7 (§2002:13.14.2 SR7, §2014:13.16.2 SR7 the
      *> same): "The data-name format of the entry-name clause shall be
      *> specified for any entry containing the GLOBAL or EXTERNAL
      *> clause, or for record descriptions associated with a file
      *> description entry that contains the EXTERNAL or GLOBAL clause."
      *> The file has two record descriptions. The first has a data-name
      *> and the second is FILLER, so a compiler that looks at the first
      *> record description only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XFD2REC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "xfd2rec.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F-REC-1 PIC X(10).
<<     01  FILLER PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
