      *>--- conformance-case
      *> id: suite14-device-mnemonic-in-set
      *> rules: [SR-12.3.7.3-7, 2014-SR-12.3.6.2-7,
      *>    2002-SR-12.2.6.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_device_mnemonic_in_accept_and_display
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR7: "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." The mnemonic-name of a
      *> device-name is written in SET, which takes the mnemonic-name
      *> of a switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLDEVST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET DEV TO ON
           STOP RUN.
