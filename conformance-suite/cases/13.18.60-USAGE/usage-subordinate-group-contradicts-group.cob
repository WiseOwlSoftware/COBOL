      *>--- conformance-case
      *> id: usage-subordinate-group-contradicts-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>    2002-SR-13.16.58.2-2, 1985-SR-VI.5.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage_group_and_subordinate_group_agree
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR2: "If the USAGE clause is written in the
      *> data description entry for a group item, it may also be
      *> written in the data description entry for any subordinate
      *> elementary item or group item, but the same usage shall be
      *> specified in both entries."
      *> The subordinate group item H states another usage than its
      *> group G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N006.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE COMPUTATIONAL.
           05 A PIC 9(4).
<<         05 H USAGE DISPLAY.
               10 B PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
