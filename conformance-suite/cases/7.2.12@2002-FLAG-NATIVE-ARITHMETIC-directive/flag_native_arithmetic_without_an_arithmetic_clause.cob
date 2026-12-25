      *>--- conformance-case
      *> id: flag_native_arithmetic_without_an_arithmetic_clause
      *> rules: [2002-GR-7.2.12.3-4, 2014-GR-7.3.13.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2002:7.2.12.3 GR4 (§2014:7.3.13.3): "If native arithmetic is
      *> in effect, no flagging of native arithmetic occurs." It is in
      *> effect here because "no ARITHMETIC clause is specified"
      *> (§2002:8.8.1.2, §2014:8.8.1.2).
      *> The control of
      *> flag_native_arithmetic_with_standard_arithmetic, which fails
      *> when the marked line is flagged here too: a compiler that
      *> flags unless the program says ARITHMETIC IS NATIVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNANONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 0.
       01 R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
       >>FLAG-NATIVE-ARITHMETIC ON
<<         ADD B TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
