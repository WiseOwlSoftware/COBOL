      *>--- conformance-case
      *> id: r85-accept-from-a-switch
      *> rules: [1985-SR-VI.6.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-accept-from-a-switch-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.5.3 SR1: "Mnemonic-name-1 in format 1 must also be
      *> specified in the SPECIAL-NAMES paragraph of the Environment
      *> Division and must be associated with a hardware device." SW-M
      *> is associated with an external switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBWF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV
           SUITE-SWITCH IS SW-M ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
<<         ACCEPT X FROM SW-M.
