      *>--- conformance-case
      *> id: flag_14_all_value_zero_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." l: "A
      *> numeric-edited data item that has a VALUE clause that
      *> specifies the figurative constant ZERO shall be flagged." The
      *> rule g is the same.
      *> The item is numeric. The directive is the same: the control of
      *> flag_14_all_value_zero, which fails when the marked line is
      *> flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF20C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 E PIC 999 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
