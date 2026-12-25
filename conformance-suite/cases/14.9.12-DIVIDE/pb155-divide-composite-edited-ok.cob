      *>--- conformance-case
      *> id: pb155-divide-composite-edited-ok
      *> rules: [SR-14.9.12.3-4, 2014-SR-14.7.6-2, 2014-SR-14.9.11.2-4,
      *>    2002-SR-14.8.11.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb155-divide-composite-edited: B has 4 integer
      *> digits and A2 has 2, so with E, whose decimal digits are 27,
      *> the composite has 4 + 27 = 31 digits, which is the limit.
      *> 10 / 7 is 1.428...
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(18) VALUE 100.
       01 A2 PIC 9(2) VALUE 10.
       01 B PIC 9(4) VALUE 7.
       01 E PIC Z9.9(27).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A2 BY B GIVING E
           DISPLAY E (1:5)
           STOP RUN.
