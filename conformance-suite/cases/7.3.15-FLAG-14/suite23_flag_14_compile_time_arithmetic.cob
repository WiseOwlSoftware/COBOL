      *>--- conformance-case
      *> id: suite23_flag_14_compile_time_arithmetic
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_compile_time_arithmetic_control
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: 7.3.6.3 GR2 leaves the arithmetic open.
      *> §2023:7.3.15.4 GR4 b): "COMPILE-TIME-ARITHMETIC-EXPRESSIONS. A
      *> compile-time arithmetic expression that could give a different
      *> result shall be flagged." The mode of arithmetic was
      *> prescribed before (§2023:E.2 item 6), and in 2023 "The
      *> implementor shall define and document which mode of arithmetic
      *> is to be used when evaluating compile-time arithmetic"
      *> (§2023:7.3.6.3 GR2). The quotient 100 / 7 has no exact decimal
      *> value, so the product after it could differ. Its value is the
      *> implementor's, so the program uses the constant and does not
      *> show it.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_compile_time_arithmetic_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 COMPILE-TIME-ARITHMETIC-EXPRESSIONS ON
<<     01 C-N CONSTANT AS 100 / 7 * 7.
       01 W-N PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE C-N TO W-N
           DISPLAY "CONSTANT TRANSLATED"
           STOP RUN.
