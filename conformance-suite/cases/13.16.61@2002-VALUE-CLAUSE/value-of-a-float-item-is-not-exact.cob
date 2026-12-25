      *>--- conformance-case
      *> id: value-of-a-float-item-is-not-exact
      *> rules: [2002-SR-13.16.61.2-2]
      *> accept: [2002]
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR2: "If the usage is other than float-short,
      *> float-long and float-extended, this value shall not require
      *> truncation of non-zero digits." So 0.1 may be the value of an
      *> item of usage float-short or float-long, although no binary
      *> number is 0.1.
      *> How close the items are to 0.1 is the implementor's, so the
      *> program asks for a range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S USAGE FLOAT-SHORT VALUE 0.1.
       01  L USAGE FLOAT-LONG VALUE 0.1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S > 0.09 AND S < 0.11
               DISPLAY "SHORT NEAR 0.1"
           ELSE
               DISPLAY "SHORT WRONG"
           END-IF
           IF L > 0.09 AND L < 0.11
               DISPLAY "LONG NEAR 0.1"
           ELSE
               DISPLAY "LONG WRONG"
           END-IF
           STOP RUN.
