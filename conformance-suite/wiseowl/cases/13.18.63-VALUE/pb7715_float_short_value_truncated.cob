      *>--- conformance-case
      *> id: pb7715_float_short_value_truncated
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 a), §2023:13.18.63.3 SR2 a): for usage
      *> FLOAT-SHORT the implementor says whether nonzero digits of the
      *> VALUE literal may be truncated. WiseOwl COBOL takes 16777217,
      *> which needs 25 bits, and stores a neighbour. The standard
      *> usages are pb7715_float_binary_value_exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715FS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE FLOAT-SHORT VALUE 16777217.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S NOT < 16777216 AND S NOT > 16777218
               DISPLAY "S NEAR" END-IF
           STOP RUN.
