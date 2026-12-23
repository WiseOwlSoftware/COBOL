      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-subscript-ref-mod
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT with EC-BOUND-REF-MOD: the occurrence out of
      *>   range has no character, so its first character is out of
      *>   range too. The run unit ends, and NOT REACHED is never
      *>   displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT VALUE "1122".
          05 GE PIC X(2) OCCURS 2 TIMES.
       01 F PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE [" GE (F) "]".
           DISPLAY GE (F) (1:1).
           DISPLAY "NOT REACHED".
           STOP RUN.
