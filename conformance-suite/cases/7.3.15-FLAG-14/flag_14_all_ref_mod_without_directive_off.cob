      *>--- conformance-case
      *> id: flag_14_all_ref_mod_without_directive_off
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_all_ref_mod_without_directive_off_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." i: "A
      *> reference modification of a data-item shall be flagged" when
      *> "the REF-MOD-ZERO-LENGTH directive is not explicitly specified
      *> as either ON or OFF" and "the TURN directive for
      *> EC-BOUND-REF-MOD is turned on, either implicitly or
      *> explicitly".
      *> A TURN directive for EC-BOUND turns the condition on
      *> implicitly, and there is no REF-MOD-ZERO-LENGTH directive. The
      *> control, flag_14_all_ref_mod_without_directive_off_control,
      *> has the same directive, and its marked line does not meet the
      *> condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCD".
       01 W-L PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-BOUND CHECKING ON
       >>FLAG-14 ALL ON
<<         DISPLAY W-A(2:W-L)
           STOP RUN.
