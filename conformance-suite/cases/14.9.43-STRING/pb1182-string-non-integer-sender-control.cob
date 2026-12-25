      *>--- conformance-case
      *> id: pb1182-string-non-integer-sender-control
      *> rules: [SR-14.9.43.3-8, 2014-SR-14.9.39.2-8,
      *>    2002-SR-14.8.39.2-7, 1985-SR-VI.6.25.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb1182-string-non-integer-sender: the numeric sender
      *> is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1182NSR8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 99 VALUE 12.
       01 OUT1 PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           STRING N1 DELIMITED BY SIZE INTO OUT1
           DISPLAY OUT1.
           STOP RUN.
