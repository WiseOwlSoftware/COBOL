      *>--- conformance-case
      *> id: rv_standard_compare_national_arguments
      *> rules: [RV-15.85.1-p2, 2002-RV-15.69-p2, 2014-RV-15.79-p2]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.85.1: the type of STANDARD-COMPARE is
      *> alphanumeric, for national arguments too, so its value moves
      *> to PIC X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVSCNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION STANDARD-COMPARE(N"a" N"b") TO X
           DISPLAY X
           STOP RUN.
