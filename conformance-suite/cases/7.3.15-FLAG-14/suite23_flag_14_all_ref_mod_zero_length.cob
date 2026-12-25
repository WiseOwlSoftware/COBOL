      *>--- conformance-case
      *> id: suite23_flag_14_all_ref_mod_zero_length
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_ref_mod_zero_length_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL applies every option, here REF-MOD-ZERO-LENGTH, GR4 i). The
      *> marked line is one that no other option flags.
      *> The warning changes no result.
      *> Fails if ALL leaves the option out. The control,
      *> suite23_flag_14_ref_mod_zero_length_control,
      *> is the same program without the directive: its marked line
      *> draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14LI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCD".
       01 W-L PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       >>FLAG-14 ALL ON
<<         DISPLAY W-A(2:W-L)
           STOP RUN.
