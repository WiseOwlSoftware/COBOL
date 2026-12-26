      *>--- conformance-case
      *> id: flag_14_on_for_what_follows
      *> rules: [GR-7.3.15.4-2]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_on_for_what_follows_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR2: with ON "the warning mechanism is enabled
      *> for that option for all text that follows" until a directive
      *> turns it off. The numeric-edited item with VALUE ZERO (GR4 l)
      *> stands between ON and OFF. In the control it stands before the
      *> directive with ON.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that takes the last setting
      *> for the whole compilation group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-ZERO ON
<<     01 E PIC ZZ9 VALUE ZERO.
       >>FLAG-14 VALUE-ZERO OFF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
