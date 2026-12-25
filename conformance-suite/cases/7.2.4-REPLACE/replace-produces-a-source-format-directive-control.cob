      *>--- conformance-case
      *> id: replace-produces-a-source-format-directive-control
      *> rules: [2002-GR-7.1.3.3-9, 2014-GR-7.2.3.3-9, GR-7.2.4.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of replace-produces-a-source-format-directive: the
      *> word QAA becomes AAA, a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLSRCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<     REPLACE LEADING ==Q== BY ==A==. DISPLAY QAA.
           DISPLAY "END".
           STOP RUN.
