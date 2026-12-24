      *>--- conformance-case
      *> id: r85-set-to-true-of-a-switch-condition
      *> rules: [1985-SR-VI.6.23.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.23.3 SR6: "Condition-name-1 must be associated with
      *> a conditional variable."
      *> S-ON is the condition-name of the status of a switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C53.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW ON STATUS IS S-ON OFF STATUS IS S-OFF.
       PROCEDURE DIVISION.
       M.
           SET S-ON TO TRUE.
           STOP RUN.
