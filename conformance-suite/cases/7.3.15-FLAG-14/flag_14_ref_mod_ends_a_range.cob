      *>--- conformance-case
      *> id: flag_14_ref_mod_ends_a_range
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_ref_mod_ends_a_range_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 i: "A reference modification of a data-item
      *> shall be flagged" with no REF-MOD-ZERO-LENGTH directive and the
      *> checking of EC-BOUND-REF-MOD on.
      *> The data item is the right end of a range that the phrase IN
      *> alphabet-name-1 follows (§2023:14.9.13.2). The control
      *> modifies the value of a function there.
      *> In the alphabet "c" is between "z" and "b".
      *> Fails if the marked line is not flagged, or if that of the
      *> control is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9834A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET DOWN-ORDER IS "z" "c" "b" "a".
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "bcda".
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       >>FLAG-14 REF-MOD-ZERO-LENGTH ON
           EVALUATE "c"
<<           WHEN "z" THRU W-A(1:1) IN DOWN-ORDER
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
