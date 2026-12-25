      *>--- conformance-case
      *> id: flag_14_all_evaluate_with_when_other_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." c: "A
      *> directive containing a WHEN phrase and a WHEN OTHER phrase
      *> shall be flagged."
      *> The directive has a WHEN phrase and no WHEN OTHER phrase. The
      *> directive is the same: the control of
      *> flag_14_all_evaluate_with_when_other, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF09C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-14 ALL ON
<<     >>EVALUATE 3
       >>WHEN 3
           DISPLAY "THREE"
       >>END-EVALUATE
           STOP RUN.
