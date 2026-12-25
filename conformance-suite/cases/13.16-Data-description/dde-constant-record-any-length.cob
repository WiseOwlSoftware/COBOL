      *>--- conformance-case
      *> id: dde-constant-record-any-length
      *> rules: [2014-SR-13.16.2-13, SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-constant-record-any-length-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13: the ANY LENGTH clause shall not be specified in an
      *> entry subordinate to one with the CONSTANT RECORD clause. The ANY LENGTH
      *> rules forbid it too in every program.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD.
<<         05  X PIC X ANY LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
