      *>--- conformance-case
      *> id: device_name_in_a_switch_entry
      *> rules: [2002-GR-8.3.1.1.2-p3, 2014-GR-8.3.1.1.2-p3,
      *>    GR-8.3.2.3.1-p3, 2002-SR-12.2.6.2-8, 2014-SR-12.3.6.2-8,
      *>    SR-12.3.7.3-8]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule restricts
      *>    the source text: a system-name of one type shall not stand
      *>    in an entry of another type"}
      *> control: switch_name_in_a_switch_entry_control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2 p3: "Within an implementation, a given
      *> system-name shall not belong to more than one of the following
      *> types of system-names: device-name, feature-name, and
      *> switch-name." The harness gives a device-name, so by this rule
      *> it is no switch-name. The entry with ON STATUS is the format of
      *> a switch-name alone (§2002:12.2.6.1), so the marked line is
      *> illegal on every implementation; without this rule an
      *> implementor could list the word as a switch-name too.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEVSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SUITE-DISPLAY-DEVICE IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO ON
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF" END-IF
           STOP RUN.
