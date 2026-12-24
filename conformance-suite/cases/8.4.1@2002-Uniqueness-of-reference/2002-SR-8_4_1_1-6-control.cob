      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-6-control
      *> rules: [2002-SR-8.4.1.1-6, 2014-SR-8.4.1-p1, 2002-SR-8.4.1-p1,
      *>    SR-8.4.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_4_1_1-6: the name FLD is qualified
      *> by its group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTESTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
           05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FLD OF GRP-B.
           STOP RUN.
