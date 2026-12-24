      *>--- conformance-case
      *> id: mnemonic_name_of_console_displayed_upon_and_set
      *> rules: [2002-SR-12.2.6.2-7]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-
      *> name, and switch-name".
      *> A DISPLAY is upon M and M is set. If CONSOLE is a device-
      *> name, M is mnemonic-name-3, which SR7 allows in an ACCEPT
      *> or a DISPLAY only, and the SET is illegal; if it is of
      *> another type, the DISPLAY is illegal (SR5, SR6); if it is
      *> no name of the implementation, the entry is.
      *> Which names there are is the implementor's (§2002:12.2.6.2
      *> SR8); this program is illegal in every implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMDVS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS M.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A" UPON M
           SET M TO ON
           STOP RUN.
