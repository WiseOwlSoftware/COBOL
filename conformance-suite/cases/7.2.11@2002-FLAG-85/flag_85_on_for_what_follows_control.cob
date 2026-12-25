      *>--- conformance-case
      *> id: flag_85_on_for_what_follows_control
      *> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR2 (§2014:7.3.12.3 GR2): the warning mechanism
      *> "is enabled for that option for all text that follows until" a
      *> directive turns the option off.
      *> The function stands before the directive with ON. The control
      *> of flag_85_on_for_what_follows, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF25C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE NV = FUNCTION NUMVAL ("56")
       >>FLAG-85 NUMVAL ON
           IF NV = 56 DISPLAY "56" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
