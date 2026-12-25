      *>--- conformance-case
      *> id: redefines-after-picture-clause
      *> rules: [SR-13.18.44.3-1, 2014-SR-13.18.44.2-1,
      *>    2002-SR-13.16.42.2-1, 1985-SR-VI.5.10.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_first_after_name
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR1: "The REDEFINES clause shall immediately
      *> follow the entry-name clause; if the entry-name clause is not
      *> specified, the REDEFINES clause shall immediately follow the
      *> level-number."
      *> The PICTURE clause stands between the data-name of B and its
      *> REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
<<     01  B PIC X(4) REDEFINES A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
