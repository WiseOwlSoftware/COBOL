      *>--- conformance-case
      *> id: pb155-divide-composite-edited
      *> rules: [SR-14.9.12.3-4, 2014-SR-14.7.6-2, 2014-SR-14.9.11.2-4,
      *>    2002-SR-14.8.11.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb155-divide-composite-edited-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR4 (§2014:14.9.11.2 SR4, §2002:14.8.11.2 SR4):
      *> the composite of operands is determined "by using all of the
      *> operands in the statement excluding the data item that follows
      *> the word REMAINDER", so the numeric-edited quotient is in it.
      *> E has 2 integer digits and 27 decimal digits, 29 in all, and A
      *> 18 integer digits: the composite has 18 + 27 = 45 digits, more
      *> than 31. Fails if the quotient, or the operands of the format
      *> with BY, are left out of the composite.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(18) VALUE 100.
       01 A2 PIC 9(2) VALUE 10.
       01 B PIC 9(4) VALUE 7.
       01 E PIC Z9.9(27).
       PROCEDURE DIVISION.
       MAIN.
<<         DIVIDE A BY B GIVING E
           DISPLAY E (1:5)
           STOP RUN.
