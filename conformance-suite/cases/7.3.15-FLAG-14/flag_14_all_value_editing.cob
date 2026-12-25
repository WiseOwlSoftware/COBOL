      *>--- conformance-case
      *> id: flag_14_all_value_editing
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_value_editing_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." j: "A
      *> VALUE clause for a numeric-edited data item that does not
      *> contain any editing symbols and is specified as a literal
      *> shall be flagged."
      *> The literal has no editing symbols. The control,
      *> flag_14_all_value_editing_control, has the same directive, and
      *> its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 ALL ON
<<     01 E PIC ZZ9.99 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
