      *>--- conformance-case
      *> id: pb153-allocate-strong-group-unrestricted-returning-ok
      *> rules: [2002-SR-14.8.3.2-5, 2014-SR-14.9.3.2-5, SR-14.9.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb153-allocate-strong-group-unrestricted-returning:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 PT TYPEDEF USAGE POINTER TO TPT.
       01 P TYPE PT.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V RETURNING P.
           STOP RUN.
