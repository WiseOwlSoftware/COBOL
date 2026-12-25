      *>--- conformance-case
      *> id: usage_function_pointer_at_level_1
      *> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14, FMT-11.5.2, FMT-10.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
      *> PROGRAM-POINTER phrase may be specified only for an elementary
      *> data item at level 1 or an elementary data item subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> The control of usage-function-pointer-in-group: the same
      *> program with the violation removed (the function-pointer is an
      *> elementary item with level 1).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C5F001 PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C5F001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C206.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C5F001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO C5F001.
       01 G.
           05 F PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
