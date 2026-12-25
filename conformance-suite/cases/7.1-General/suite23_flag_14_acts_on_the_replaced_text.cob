      *>--- conformance-case
      *> id: suite23_flag_14_acts_on_the_replaced_text
      *> rules: [GR-7.1-T2.7, GR-7.1-p2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_acts_on_the_replaced_text_control
      *> source-format: fixed
      *>---
      *> §2023:7.1 gives FLAG-14 the compilation stage, which works on
      *> "the structured compilation group", the text after the
      *> replacing actions of the text manipulation stage. The
      *> figurative constant ZERO in the VALUE clause of a
      *> numeric-edited data item, which VALUE-ZERO flags
      *> (§2023:7.3.15.4 GR4 l), exists in that text alone: the source
      *> has the word a REPLACE statement replaces.
      *> Fails if the directive acts on the text before the replacement
      *> (no clause is flagged), or if the REPLACE statement is not
      *> applied.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_acts_on_the_replaced_text_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23STG14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           REPLACE ==XX1== BY ==VALUE ZERO==.
       >>FLAG-14 VALUE-ZERO ON
<<     01 E PIC ZZ9 XX1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
