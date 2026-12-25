      *>--- conformance-case
      *> id: l1c19-multiply-composite-giving-counted-control
      *> rules: [SR-14.9.26.3-4, 2014-SR-14.7.6-2, 2014-SR-14.9.25.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c19-multiply-composite-giving-counted:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE .5.
       01 B PIC 9(10) VALUE 2.
       01 R19 PIC 9(19).
       01 R20 PIC 9(20).
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING R19
           MULTIPLY A BY B GIVING R19
           STOP RUN.
