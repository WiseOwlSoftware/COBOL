      *>--- conformance-case
      *> id: fd-indexed-without-a-record
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-indexed-without-a-record-ok
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR7: one or more record description entries shall be
      *> associated with the file description entry of an indexed file. The
      *> RECORD KEY rule is broken too, in every such program.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDIXNORC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdixnorc.dat" ORGANIZATION INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
