      *>--- conformance-case
      *> id: suite23_flag_14_evaluate_directive
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_evaluate_directive_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 c): "EVALUATE directive. A directive
      *> containing a WHEN phrase and a WHEN OTHER phrase shall be
      *> flagged."
      *> The EVALUATE directive below has both phrases.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_evaluate_directive_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-14 EVALUATE ON
<<     >>EVALUATE 3
       >>WHEN 3
           DISPLAY "THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
