      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-1-control
      *> rules: [2002-SR-8.4.1.1.2-1, 2014-SR-8.4.1.1.2-1,
      *>    1985-SR-IV.4.3.8.1-L2.1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_1_1_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
           05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD OF GRP-A.
           STOP RUN.
