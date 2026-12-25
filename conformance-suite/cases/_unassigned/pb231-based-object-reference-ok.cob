      *>--- conformance-case
      *> id: pb231-based-object-reference-ok
      *> rules: [SR-13.18.5.3-1, 2014-SR-13.18.5.2-1,
      *>    2002-SR-13.16.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb231-based-object-reference: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2FC04A37C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O PIC X BASED.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
