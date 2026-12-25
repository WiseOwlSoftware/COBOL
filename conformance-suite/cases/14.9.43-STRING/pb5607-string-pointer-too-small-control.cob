      *>--- conformance-case
      *> id: pb5607-string-pointer-too-small-control
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6, 1985-SR-VI.6.25.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb5607-string-pointer-too-small: identifier-4 can
      *> hold one more than the size of identifier-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(12) VALUE "ABCDEFGHIJKL".
       01 R PIC X(10).
       01 P1 PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO R
           STRING S1 DELIMITED BY SIZE INTO R WITH POINTER P1
             ON OVERFLOW DISPLAY "OVF"
             NOT ON OVERFLOW DISPLAY "NO-OVF" END-STRING.
           DISPLAY "[" R "]".
           STOP RUN.
