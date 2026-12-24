      *>--- conformance-case
      *> id: suite23_flag_14_all_off
      *> rules: [GR-7.3.15.4-3, GR-7.3.15.4-2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_all_off_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." The two options that
      *> flag the figurative constant ZERO of a numeric-edited item
      *> (GR4 g and l) are on; in the control, OFF for ALL of the
      *> options stands before the item.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_all_off_control, is the same program with OFF
      *> for all options after them: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14AO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO NUM-ED-ZERO-FIGCONST ON
<<     01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
