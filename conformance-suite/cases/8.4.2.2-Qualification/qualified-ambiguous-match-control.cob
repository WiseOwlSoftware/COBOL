      *>--- conformance-case
      *> id: qualified-ambiguous-match-control
      *> rules: [SR-8.4.2.2.3-1, 2014-SR-8.4.1.1.2-1,
      *>    2002-SR-8.4.1.1.2-1, 1985-SR-IV.4.3.8.1-L2.1,
      *>    1985-SR-IV.4.3.8.1-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of qualified-ambiguous-match: G2 as a second
      *> qualifier leaves one item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R31NEGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           02  X.
               03  Y PIC X VALUE "A".
       01  G2.
           02  X.
               03  Y PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Y IN X IN G2.
           STOP RUN.
