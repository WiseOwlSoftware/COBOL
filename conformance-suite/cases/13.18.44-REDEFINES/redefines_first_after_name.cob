      *>--- conformance-case
      *> id: redefines_first_after_name
      *> rules: [SR-13.18.44.3-1, 2014-SR-13.18.44.2-1,
      *>    2002-SR-13.16.42.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR1: "The REDEFINES clause shall immediately
      *> follow the entry-name clause; if the entry-name clause is not
      *> specified, the REDEFINES clause shall immediately follow the
      *> level-number."
      *> The control of redefines-after-picture-clause: the same
      *> program with the violation removed (the REDEFINES clause
      *> stands immediately after the data-name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C034.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
       01  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
