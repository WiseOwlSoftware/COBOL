      *>--- conformance-case
      *> id: pb1180-string-all-figurative-sender-control
      *> rules: [SR-14.9.43.3-2, 2014-SR-14.9.39.2-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb1180-string-all-figurative-sender: ZEROES without
      *> the word ALL, which is one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1180NALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1 PIC X(10) VALUE ".........".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING ZEROES DELIMITED BY SIZE INTO OUT1
           DISPLAY OUT1
           STOP RUN.
