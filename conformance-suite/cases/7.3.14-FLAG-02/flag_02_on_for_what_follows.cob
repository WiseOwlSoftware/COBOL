      *>--- conformance-case
      *> id: flag_02_on_for_what_follows
      *> rules: [GR-7.3.14.4-2, 2014-GR-7.3.11.3-2]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_on_for_what_follows_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR2 (§2014:7.3.11.3 GR2): with ON "the warning
      *> mechanism is enabled for that option for all text that follows"
      *> until a directive turns it off. The MOVE of an
      *> alphanumeric-edited item to itself (GR4 d) stands between ON
      *> and OFF. In the control it stands before the directive with ON.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that takes the last setting
      *> for the whole compilation group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
<<         MOVE AE TO AE
       >>FLAG-02 MOVE-TO-SAME-NAME OFF
           DISPLAY "END"
           STOP RUN.
