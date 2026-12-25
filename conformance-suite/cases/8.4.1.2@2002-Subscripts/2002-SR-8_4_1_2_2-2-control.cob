      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-2-control
      *> rules: [2002-SR-8.4.1.2.2-2, 2014-SR-8.4.1.2.2-2,
      *>    SR-8.4.2.3.3-2, 1985-SR-IV.4.3.8.2.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_1_2_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-ITEM.
           STOP RUN.
