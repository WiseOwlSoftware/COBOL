      *>--- conformance-case
      *> id: r85-switch-mnemonic-name-outside-set
      *> rules: [1985-SR-VI.4.5.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR1: "If implementor-name-1 references an
      *> external switch, the associated mnemonic-name may be specified
      *> only in the SET statement."
      *> The ACCEPT statement names the mnemonic-name of the switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS S1-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(8).
       PROCEDURE DIVISION.
       M.
           ACCEPT X FROM SW1.
           STOP RUN.
