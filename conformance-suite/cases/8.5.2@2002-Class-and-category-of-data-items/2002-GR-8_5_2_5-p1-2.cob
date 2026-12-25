      *>--- conformance-case
      *> id: 2002-GR-8_5_2_5-p1-2
      *> rules: [2002-GR-8.5.2.5-p1, 2014-GR-8.5.2.5-p1,
      *>    GR-8.5.2.6-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The class of each
      *>    operand is in the source text"}
      *> control: 2002-GR-8_5_2_5-p1-2-ok
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.5 p1 (§2014:8.5.2.5, §2023:8.5.2.6): an item of usage
      *> data-pointer "is of category data-pointer", so it is not numeric
      *> and is no operand of a comparison with a number.
      *> Fails if a pointer is taken for an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P0 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P0 TO NULL
<<         IF P0 = 5
               DISPLAY "EQ"
           END-IF
           STOP RUN.
