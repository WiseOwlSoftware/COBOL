      *>--- conformance-case
      *> id: set-user-default-locale-to-system-default
      *> rules: [SR-14.9.39.3-25, 2014-SR-14.9.35.2-25,
      *>    2002-SR-14.8.35.2-24]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_35_2-25-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR25 (§2014:14.9.35.2 SR25, §2002:14.8.35.2
      *> SR24): "If USER-DEFAULT is specified as the first operand,
      *> identifier-10 or locale-name-1 shall be specified in the TO
      *> phrase." SYSTEM-DEFAULT is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLUDSD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ES IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
<<         SET LOCALE USER-DEFAULT TO SYSTEM-DEFAULT
           DISPLAY "DONE"
           STOP RUN.
