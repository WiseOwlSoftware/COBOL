      *>--- conformance-case
      *> id: suite14_flag_02_off
      *> rules: [GR-7.3.14.4-3, 2014-GR-7.3.11.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled."
      *> The form of a warning is the implementor's (§2014:7.3.11.3
      *> GR1), so no program can show that one is absent. A MOVE of an
      *> alphanumeric-edited item to itself is a statement that
      *> MOVE-TO-SAME-NAME flags (§2014:7.3.11.3 GR4 d). It stands
      *> after OFF for that option and after OFF for all of them; the
      *> program is accepted and runs as if there were no directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
           DISPLAY AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
       >>FLAG-02 MOVE-TO-SAME-NAME OFF
           MOVE AE TO AE
       >>FLAG-02 ALL ON
       >>FLAG-02 ALL OFF
           MOVE AE TO AE
           MOVE "EFGH" TO AE
           DISPLAY AE
           STOP RUN.
