      *>--- conformance-case
      *> id: usage-subordinate-contradicts-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>    2002-SR-13.16.58.2-2, 1985-SR-VI.5.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage_group_and_subordinate_agree
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR2: "If the USAGE clause is written in the
      *> data description entry for a group item, it may also be
      *> written in the data description entry for any subordinate
      *> elementary item or group item, but the same usage shall be
      *> specified in both entries."
      *> B specifies DISPLAY inside a group that specifies
      *> COMPUTATIONAL; the picture of B is numeric, so only the usages
      *> disagree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMPUTATIONAL.
           05  A PIC 9(4).
<<         05  B PIC 9(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
