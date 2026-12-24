      *>--- conformance-case
      *> id: mnemonic_name_of_c01_advanced_and_displayed_upon
      *> rules: [2002-SR-12.2.6.2-6, 2002-SR-14.8.10.2-2]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-
      *> name, and switch-name".
      *> A WRITE advances by M and a DISPLAY is upon M. If C01 is a
      *> feature-name, M is mnemonic-name-2, which SR6 allows in a
      *> SEND or a WRITE only, and the DISPLAY is illegal; if it is
      *> of another type, the WRITE is illegal (SR5, SR7); if it is
      *> no name of the implementation, the entry is.
      *> Which names there are is the implementor's (§2002:12.2.6.2
      *> SR8); this program is illegal in every implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNEMFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS M.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "MNEMFT.DAT".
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
