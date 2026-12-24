      *>--- conformance-case
      *> id: suite23_flag_14_ref_mod_zero_length
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_ref_mod_zero_length_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 i): "REF-MOD-ZERO-LENGTH. A reference
      *> modification of a data-item shall be flagged"
      *> The two conditions hold: no REF-MOD-ZERO-LENGTH directive is
      *> specified, and a TURN directive turns EC-BOUND-REF-MOD on. The
      *> length is two, so no exception condition exists.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_ref_mod_zero_length_control, is the same
      *> program without the directive: its marked line draws no flag.
      *> Fails if the compiler reports no diagnostic at the marked line
      *> that it does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCD".
       01 W-L PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       >>FLAG-14 REF-MOD-ZERO-LENGTH ON
<<         DISPLAY W-A(2:W-L)
           STOP RUN.
