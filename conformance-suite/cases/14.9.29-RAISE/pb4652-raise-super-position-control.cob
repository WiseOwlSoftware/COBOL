      *>--- conformance-case
      *> id: pb4652-raise-super-position-control
      *> rules: [SR-14.9.29.3-2, 2002-SR-14.8.28.2-2,
      *>    2014-SR-14.9.28.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb4652-raise-super-position:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "M".
           STOP RUN.
