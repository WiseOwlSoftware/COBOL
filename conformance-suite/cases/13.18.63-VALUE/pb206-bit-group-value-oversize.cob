      *>--- conformance-case
      *> id: pb206-bit-group-value-oversize
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR10: "Boolean literals in the VALUE clause of
      *> a bit group item shall not exceed the size of the group item."
      *> GI is a bit group of two items of two boolean positions, so
      *> its size is four; its literal has six.
      *> §2014:13.18.63.2 SR6 and §2002:13.16.61.2 SR6 are the same.
      *> Fails if the literal is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GI GROUP-USAGE BIT VALUE B"101010".
          05 I1 PIC 1(2).
          05 I2 PIC 1(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X"
           STOP RUN.
