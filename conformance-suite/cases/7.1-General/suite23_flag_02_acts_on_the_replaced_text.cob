      *>--- conformance-case
      *> id: suite23_flag_02_acts_on_the_replaced_text
      *> rules: [GR-7.1-T2.6, GR-7.1-p2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}, why: "the
      *>    directive and the statement are in the source text"}
      *> control: suite23_flag_02_acts_on_the_replaced_text_control
      *> source-format: fixed
      *>---
      *> §2023:7.1 gives FLAG-02 the compilation stage, which works on
      *> "the structured compilation group", the text after the
      *> replacing actions of the text manipulation stage. The MOVE of
      *> an alphanumeric-edited item to itself, which MOVE-TO-SAME-NAME
      *> flags (§2023:7.3.14.4 GR4 d), exists in that text alone: the
      *> source has the word a REPLACE statement replaces.
      *> The output shows the program with the statement in it; the
      *> warning is judged beside it.
      *> Fails if the directive acts on the text before the replacement
      *> (no statement is flagged), or if the REPLACE statement is not
      *> applied.
      *> The marked line is flagged. The control,
      *> suite23_flag_02_acts_on_the_replaced_text_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23STG02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XBX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A.
           DISPLAY "[" A "]".
           REPLACE ==XX1== BY ==MOVE A TO A==.
       >>FLAG-02 MOVE-TO-SAME-NAME ON
<<         XX1
           DISPLAY "END"
           STOP RUN.
