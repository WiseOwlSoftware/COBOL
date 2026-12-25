      *>--- conformance-case
      *> id: pb3567-value-plus-literal-unsigned-subject-ok
      *> rules: [SR-13.18.63.3-3, 2002-SR-13.16.61.2-3,
      *>    2014-SR-13.18.63.2-3, 1985-SR-VI.5.15.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb3567-value-plus-literal-unsigned-subject: the
      * same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C29F2F5F74.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
