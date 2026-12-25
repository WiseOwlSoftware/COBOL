      *>--- conformance-case
      *> id: flag_85_on_for_what_follows
      *> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_85_on_for_what_follows_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR2 (§2014:7.3.12.3 GR2): the warning mechanism
      *> "is enabled for that option for all text that follows until" a
      *> directive turns the option off.
      *> The function stands between ON and OFF. The control is
      *> flag_85_on_for_what_follows_control: the function stands
      *> before the directive with ON.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF25.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-85 NUMVAL ON
<<         COMPUTE NV = FUNCTION NUMVAL ("56")
       >>FLAG-85 NUMVAL OFF
           IF NV = 56 DISPLAY "56" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
