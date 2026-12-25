      *>--- conformance-case
      *> id: flag_14_all_ref_mod_without_directive_on_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a: "ALL. All of the options apply." i: "A
      *> reference modification of a data-item shall be flagged" when
      *> "the REF-MOD-ZERO-LENGTH directive is not explicitly specified
      *> as either ON or OFF" and "the TURN directive for
      *> EC-BOUND-REF-MOD is turned on, either implicitly or
      *> explicitly".
      *> A REF-MOD-ZERO-LENGTH directive specifies ON. The directive is
      *> the same: the control of
      *> flag_14_all_ref_mod_without_directive_on, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF17C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCD".
       01 W-L PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       >>REF-MOD-ZERO-LENGTH ON
       >>FLAG-14 ALL ON
<<         DISPLAY W-A(2:W-L)
           STOP RUN.
