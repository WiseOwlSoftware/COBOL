      *>--- conformance-case
      *> id: set-true-later-switch-condition-85-control
      *> rules: [1985-SR-VI.6.23.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of set-true-later-switch-condition-85: both
      *> condition-names have a conditional variable, F and G, and both
      *> receive "Y".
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
           SET F-Y G-Y TO TRUE.
           DISPLAY F G.
           STOP RUN.
