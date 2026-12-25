      *>--- conformance-case
      *> id: g2-dde-fd-external-filler-record
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7,
      *>    1985-SR-X.4.3.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g2-dde-fd-external-filler-record-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR7 - "The data-name format of the entry-name
      *> clause shall be specified for any entry containing the GLOBAL
      *> or EXTERNAL clause, or for record descriptions associated with
      *> a file description entry that contains the EXTERNAL or GLOBAL
      *> clause."
      *> Leg: a record description of an FD EXTERNAL
      *> written as FILLER.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2sr7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
<<     01  FILLER PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
