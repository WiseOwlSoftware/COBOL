      *>--- conformance-case
      *> id: flag_14_all_value_figurative_constant
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_value_figurative_constant_control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." k: "A
      *> figurative constant specified in the VALUE clause of a data
      *> item with no specified length shall be flagged." The length of
      *> an item with a DYNAMIC LENGTH clause "can vary"
      *> (§2023:13.18.19.4 GR1).
      *> The description specifies no length, and the value has the
      *> length of the literal (§2023:8.3.3.6.4 GR3). The control,
      *> flag_14_all_value_figurative_constant_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 C PIC X DYNAMIC LENGTH VALUE ALL "ab".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" C "]"
           STOP RUN.
