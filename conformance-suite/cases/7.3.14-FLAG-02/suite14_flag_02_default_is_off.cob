      *>--- conformance-case
      *> id: suite14_flag_02_default_is_off
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off."
      *> The form of a warning is the implementor's (§2014:7.3.11.3
      *> GR1), so no program can show that one is absent. The first
      *> MOVE of the alphanumeric-edited item to itself, which
      *> MOVE-TO-SAME-NAME flags (§2014:7.3.11.3 GR4 d), has no
      *> directive before it; the second follows one that turns the
      *> option on. The program is accepted, and it runs the same with
      *> the option off by default and on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14F2DEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE
           DISPLAY AE
           MOVE AE TO AE
           MOVE "EFGH" TO AE
           DISPLAY AE
       >>FLAG-02 MOVE-TO-SAME-NAME ON
           MOVE AE TO AE
           DISPLAY "END"
           STOP RUN.
