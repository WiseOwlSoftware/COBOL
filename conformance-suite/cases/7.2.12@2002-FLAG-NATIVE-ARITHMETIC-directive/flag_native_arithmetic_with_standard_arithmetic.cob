      *>--- conformance-case
      *> id: flag_native_arithmetic_with_standard_arithmetic
      *> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2,
      *>    2002-GR-7.2.12.3-4, 2014-GR-7.3.13.3-4]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_native_arithmetic_without_an_arithmetic_clause
      *> requires: [A.3-16, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:7.2.12.3 GR2: "If standard arithmetic has been specified
      *> or implied for the source unit and ON is explicitly or
      *> implicitly specified, flagging is enabled for any operation
      *> that uses or has the potential to use native arithmetic." ON
      *> is explicit. An operand of usage binary-long makes "the
      *> techniques used ... those specified for native arithmetic"
      *> (§2002:8.8.1.3).
      *> The control,
      *> flag_native_arithmetic_without_an_arithmetic_clause, has no
      *> OPTIONS paragraph. Fails if the marked line is not flagged, or
      *> if the one of the control is flagged too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNASTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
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
