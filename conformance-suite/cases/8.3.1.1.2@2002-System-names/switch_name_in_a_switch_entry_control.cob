      *>--- conformance-case
      *> id: switch_name_in_a_switch_entry_control
      *> rules: [2002-GR-8.3.1.1.2-p3, 2014-GR-8.3.1.1.2-p3,
      *>    GR-8.3.2.3.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of feature_name_in_a_switch_entry and
      *> device_name_in_a_switch_entry: the entry names a switch-name
      *> (§2002:12.2.6.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO ON
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF" END-IF
           STOP RUN.
