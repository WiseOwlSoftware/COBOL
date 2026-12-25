      *>--- conformance-case
      *> id: 1985-SR-VI_6_5_3-1-control
      *> rules: [1985-SR-VI.6.5.3-1, 1985-SR-IV.4.2.2.1.1.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.5.3 SR1: "Mnemonic-name-1 in format 1 must also be
      *> specified in the SPECIAL-NAMES paragraph of the Environment
      *> Division and must be associated with a hardware device." The
      *> program without the violation; the control of
      *> 1985-SR-VI_6_5_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBVC.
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
           ACCEPT X FROM DEV.
