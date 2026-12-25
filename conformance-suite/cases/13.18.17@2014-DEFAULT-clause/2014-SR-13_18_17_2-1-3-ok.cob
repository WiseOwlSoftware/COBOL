      *>--- conformance-case
      *> id: 2014-SR-13_18_17_2-1-3-ok
      *> rules: [SR-13.18.17.3-1, 2014-SR-13.18.17.2-1,
      *>    2002-SR-13.16.16.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_17_2-1-3: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28DA2EFD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SUBJ PIC X DEFAULT NONE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
