      *>--- conformance-case
      *> id: flag_14_on_for_what_follows_control
      *> rules: [GR-7.3.15.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR2: with ON "the warning mechanism is enabled
      *> for that option for all text that follows" until a directive
      *> turns it off. The item stands before the directive with ON. The
      *> control of flag_14_on_for_what_follows, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 E PIC ZZ9 VALUE ZERO.
       >>FLAG-14 VALUE-ZERO ON
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
