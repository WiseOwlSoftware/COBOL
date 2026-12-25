      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1-control
      *> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1,
      *>    SR-13.18.52.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR1 (§2014:13.18.52.2 SR1, §2002:13.16.50.2
      *> SR1):
      *> the SIGN clause may be specified for "an alphanumeric group
      *> item, national group item, or strongly-typed group item".
      *> The bit group has no SIGN clause here; the national group and
      *> the alphanumeric group have one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52BITC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE IS BIT.
           05  A PIC 1(4).
       01  N GROUP-USAGE IS NATIONAL SIGN IS LEADING SEPARATE.
           05  B PIC S9(4).
       01  H SIGN IS LEADING.
           05  C PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
