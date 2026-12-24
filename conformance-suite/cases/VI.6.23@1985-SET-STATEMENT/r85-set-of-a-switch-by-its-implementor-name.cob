      *>--- conformance-case
      *> id: r85-set-of-a-switch-by-its-implementor-name
      *> rules: [1985-SR-VI.6.23.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR5: "Mnemonic-name-1 must be associated with
      *> an external switch, the status of which can be altered."
      *> SWITCH-1 is the implementor-name of the switch; no
      *> mnemonic-name is associated with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C52.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS S-ON OFF STATUS IS S-OFF.
       PROCEDURE DIVISION.
       M.
           SET SWITCH-1 TO ON.
           STOP RUN.
