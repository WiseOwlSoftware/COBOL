      *>--- conformance-case
      *> id: set-true-later-switch-condition-85
      *> rules: [1985-SR-VI.6.23.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-true-later-switch-condition-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR6: "Condition-name-1 must be associated with
      *> a conditional variable." The first condition-name of the marked
      *> statement has one, F; the second is the name of the on status
      *> of an external switch. Fails if only the first one before TO
      *> TRUE is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X VALUE "N".
           88  F-Y VALUE "Y".
       01  G PIC X VALUE "N".
           88  G-Y VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET F-Y SW-ON TO TRUE.
           DISPLAY F G.
           STOP RUN.
