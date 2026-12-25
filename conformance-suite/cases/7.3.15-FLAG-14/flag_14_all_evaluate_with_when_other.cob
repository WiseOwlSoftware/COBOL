      *>--- conformance-case
      *> id: flag_14_all_evaluate_with_when_other
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_evaluate_with_when_other_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." c: "A
      *> directive containing a WHEN phrase and a WHEN OTHER phrase
      *> shall be flagged."
      *> The directive has both phrases. The control,
      *> flag_14_all_evaluate_with_when_other_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF09.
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
