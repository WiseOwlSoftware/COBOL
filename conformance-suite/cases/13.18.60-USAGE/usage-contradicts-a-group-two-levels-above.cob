      *>--- conformance-case
      *> id: usage-contradicts-a-group-two-levels-above
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>    2002-SR-13.16.58.2-2, 1985-SR-VI.5.14.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage-agrees-with-a-group-two-levels-above
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR2: "If the USAGE clause is written in the
      *> data description entry for a group item, it may also be
      *> written in the data description entry for any subordinate
      *> elementary item or group item, but the same usage shall be
      *> specified in both entries."
      *> B is subordinate to G through H, which has no USAGE clause,
      *> and contradicts G. Its picture is numeric, so only the usages
      *> disagree. Fails if a usage is compared with the one of the
      *> immediately containing group alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52USG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMPUTATIONAL.
           05  H.
               10  A PIC 9(4).
<<             10  B PIC 9(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
