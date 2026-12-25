      *>--- conformance-case
      *> id: switch-mnemonic-as-condition
      *> rules: [2002-SR-8.4.3.2-1, SR-8.4.4.3-1, 2014-SR-8.4.3.2-1,
      *>    2002-SR-8.8.4.1.5-p1, 2014-SR-8.8.4.1.5-p1, SR-8.8.4.6.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: switch-mnemonic-as-condition-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWMNEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1 ON STATUS IS SW1-ON.
       PROCEDURE DIVISION.
<<         IF SW1
               CONTINUE
           END-IF
           DISPLAY "OK"
           STOP RUN.
