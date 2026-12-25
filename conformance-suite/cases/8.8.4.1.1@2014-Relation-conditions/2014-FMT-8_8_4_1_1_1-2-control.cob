      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_1_1-2-control
      *> rules: [2002-FMT-8.8.4.1.1.1, 2014-FMT-8.8.4.1.1.1,
      *>    FMT-8.8.4.2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-FMT-8_8_4_1_1_1-2: the same program with
      *> the operator =, which format 2 has. B"1010" and B"0101"
      *> differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLORD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA PIC 1(4) VALUE B"1010".
       01  BB PIC 1(4) VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF BA = BB
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
