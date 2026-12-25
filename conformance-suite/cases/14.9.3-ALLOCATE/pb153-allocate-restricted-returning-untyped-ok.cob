      *>--- conformance-case
      *> id: pb153-allocate-restricted-returning-untyped-ok
      *> rules: [2002-SR-14.8.3.2-4, 2014-SR-14.9.3.2-4, SR-14.9.3.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb153-allocate-restricted-returning-untyped:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 W TYPE TPT BASED.
       01 P TYPE PTR-T.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE W RETURNING P.
           STOP RUN.
