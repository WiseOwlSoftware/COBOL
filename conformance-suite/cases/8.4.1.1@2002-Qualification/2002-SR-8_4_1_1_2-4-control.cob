      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-4-control
      *> rules: [2002-SR-8.4.1.1.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_1_1_2-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALORD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 GRP-B.
             10 FLD PIC X VALUE "X".
       PROCEDURE DIVISION.
           DISPLAY FLD OF GRP-B OF GRP-A.
           STOP RUN.
