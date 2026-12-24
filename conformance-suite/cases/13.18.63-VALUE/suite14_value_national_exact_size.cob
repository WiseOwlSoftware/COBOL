      *>--- conformance-case
      *> id: suite14_value_national_exact_size
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR5: "National literals in the VALUE clause of
      *> an elementary item shall not exceed the size indicated by an
      *> explicit PICTURE clause."
      *> The national literal has the size of the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W19TTMT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X1 = N"AB" DISPLAY "AB" END-IF
           STOP RUN.
