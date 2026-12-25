      *>--- conformance-case
      *> id: divide-by-a-nonnumeric-literal-control
      *> rules: [SR-14.9.12.3-3, 2014-SR-14.9.11.2-3,
      *>    2002-SR-14.8.11.2-3, 1985-SR-VI.6.11.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of divide-by-a-nonnumeric-literal: the divisor is
      *> numeric. Q is 8 / 2 = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVBYL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 8 BY 2 GIVING Q.
           DISPLAY Q.
           STOP RUN.
