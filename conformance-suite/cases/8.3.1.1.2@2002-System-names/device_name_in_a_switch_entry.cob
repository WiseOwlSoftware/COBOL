      *>--- conformance-case
      *> id: device_name_in_a_switch_entry
      *> rules: [2002-GR-8.3.1.1.2-p3, 2014-GR-8.3.1.1.2-p3,
      *>    GR-8.3.2.3.1-p3]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2 p3: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-name,
      *> and switch-name."
      *> The harness gives a device-name, so by this rule it is no
      *> switch-name. The entry with ON STATUS is the format of a
      *> switch-name alone (§2002:12.2.6.1), so the source is illegal
      *> on every implementation. Without this rule an implementor
      *> could list the word as a switch-name too, and it would be
      *> legal. system_names_of_three_types has the legal form.
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEVSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF" END-IF
           STOP RUN.
