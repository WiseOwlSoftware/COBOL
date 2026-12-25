      *>--- conformance-case
      *> id: switch-mnemonic-as-condition-control
      *> rules: [2002-SR-8.4.3.2-1, SR-8.4.4.3-1, 2014-SR-8.4.3.2-1,
      *>    2002-SR-8.8.4.1.5-p1, 2014-SR-8.8.4.1.5-p1, SR-8.8.4.6.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> switch-mnemonic-as-condition:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWMNEM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1 ON STATUS IS SW1-ON.
       PROCEDURE DIVISION.
           IF SW1-ON
               CONTINUE
           END-IF
           DISPLAY "OK"
           STOP RUN.
