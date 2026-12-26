      *>--- conformance-case
      *> id: flag_14_ref_mod_ends_a_range_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> The control of flag_14_ref_mod_ends_a_range. The reference
      *> modification of the marked line is of a function's value, a
      *> function-identifier without the word FUNCTION (§2023:8.4.3.2.3
      *> SR2), and §2023:7.3.15.4 GR4 i flags "A reference modification
      *> of a data-item", so the line is not flagged.
      *> In the alphabet "c" is between "z" and "b".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9834C.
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
<<           WHEN "z" THRU LOWER-CASE(W-A)(1:1) IN DOWN-ORDER
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
