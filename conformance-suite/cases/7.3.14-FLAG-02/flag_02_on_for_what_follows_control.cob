      *>--- conformance-case
      *> id: flag_02_on_for_what_follows_control
      *> rules: [GR-7.3.14.4-2, 2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR2 (§2014:7.3.11.3 GR2): with ON "the warning
      *> mechanism is enabled for that option for all text that follows"
      *> until a directive turns it off. The MOVE stands before the
      *> directive with ON. The control of flag_02_on_for_what_follows,
      *> which fails when the marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
<<         MOVE AE TO AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
           DISPLAY "END"
           STOP RUN.
