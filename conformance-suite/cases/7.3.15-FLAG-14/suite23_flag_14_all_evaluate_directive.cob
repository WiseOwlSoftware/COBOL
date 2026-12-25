      *>--- conformance-case
      *> id: suite23_flag_14_all_evaluate_directive
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_evaluate_directive_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL applies every option, here EVALUATE, GR4 c). The
      *> marked line is one that no other option flags.
      *> The warning changes no result.
      *> Fails if ALL leaves the option out. The control,
      *> suite23_flag_14_evaluate_directive_control,
      *> is the same program without the directive: its marked line
      *> draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14LC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-14 ALL ON
<<     >>EVALUATE 3
       >>WHEN 3
           DISPLAY "THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
