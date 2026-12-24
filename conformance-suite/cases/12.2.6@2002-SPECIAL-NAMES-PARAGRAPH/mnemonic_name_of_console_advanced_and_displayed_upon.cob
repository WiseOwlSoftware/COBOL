      *>--- conformance-case
      *> id: mnemonic_name_of_console_advanced_and_displayed_upon
      *> rules: [2002-SR-12.2.6.2-7]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-
      *> name, and switch-name".
      *> A WRITE advances by M and a DISPLAY is upon M. If CONSOLE
      *> is a device-name, M is mnemonic-name-3, which SR7 allows
      *> in an ACCEPT or a DISPLAY only, and the WRITE is illegal;
      *> if it is of another type, the DISPLAY is illegal (SR5,
      *> SR6); if it is no name of the implementation, the entry
      *> is.
      *> Which names there are is the implementor's (§2002:12.2.6.2
      *> SR8); this program is illegal in every implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMDV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS M.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "MNEMDV.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "A" TO R
           WRITE R AFTER ADVANCING M
           CLOSE F
           DISPLAY "A" UPON M
           STOP RUN.
