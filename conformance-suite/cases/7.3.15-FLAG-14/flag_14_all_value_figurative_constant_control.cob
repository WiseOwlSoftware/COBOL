      *>--- conformance-case
      *> id: flag_14_all_value_figurative_constant_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." k: "A
      *> figurative constant specified in the VALUE clause of a data
      *> item with no specified length shall be flagged." The length of
      *> an item with a DYNAMIC LENGTH clause "can vary"
      *> (§2023:13.18.19.4 GR1).
      *> The picture specifies the length four. The directive is the
      *> same: the control of flag_14_all_value_figurative_constant,
      *> which fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF19C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 C PIC X(4) VALUE ALL "ab".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" C "]"
           STOP RUN.
