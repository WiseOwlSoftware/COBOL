      *>--- conformance-case
      *> id: flag_14_all_ref_mod_checked_by_ec_all_control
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
      *> The TURN directive is for another condition. The directive is
      *> the same: the control of
      *> flag_14_all_ref_mod_checked_by_ec_all, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF15C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCD".
       01 W-L PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-SIZE CHECKING ON
       >>FLAG-14 ALL ON
<<         DISPLAY W-A(2:W-L)
           STOP RUN.
