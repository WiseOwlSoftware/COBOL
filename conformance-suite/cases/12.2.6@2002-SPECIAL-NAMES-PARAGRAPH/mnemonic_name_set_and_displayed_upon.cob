      *>--- conformance-case
      *> id: mnemonic_name_set_and_displayed_upon
      *> rules: [2002-SR-12.2.6.2-5, 2002-SR-14.8.10.2-2]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-
      *> name, and switch-name".
      *> M is set and is displayed upon. If SWITCH-1 is a switch-
      *> name, M is mnemonic-name-1, which SR5 allows in a SET
      *> statement only, and the DISPLAY is illegal; if it is of
      *> another type, the SET is illegal (SR6, SR7); if it is no
      *> name of the implementation, the entry is.
      *> Which names there are is the implementor's (§2002:12.2.6.2
      *> SR8), so no accepted program is portable; this one is
      *> illegal in every implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS M.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET M TO ON
           DISPLAY "A" UPON M
           STOP RUN.
