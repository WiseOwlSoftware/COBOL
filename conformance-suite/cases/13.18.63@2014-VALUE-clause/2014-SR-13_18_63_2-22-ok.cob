      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-22-ok
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_63_2-22: literal-4 is no
      *> literal-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VP4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
          88 C VALUE 1 2 WHEN SET TO FALSE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
