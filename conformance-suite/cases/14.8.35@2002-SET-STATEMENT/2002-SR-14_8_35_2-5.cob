      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-5
      *> rules: [2002-SR-14.8.35.2-5, 2002-GR-14.8.35.3-4,
      *>    2002-GR-8.3.1.1.1.16-p1, 2002-FMT-14.8.35.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR5: "Mnemonic-name-1 shall be associated
      *> with an external switch, the status of which may be altered."
      *> SW is the mnemonic-name of such a switch, so each SET
      *> statement is accepted and the status shown after it is the
      *> one the statement names. A program that refuses the
      *> mnemonic-name or leaves the switch as it was fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW
               ON STATUS IS SW-UP
               OFF STATUS IS SW-DOWN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO OFF
           PERFORM SHOW-STATUS
           SET SW TO ON
           PERFORM SHOW-STATUS
           SET SW TO OFF
           PERFORM SHOW-STATUS
           STOP RUN.
       SHOW-STATUS.
           IF SW-UP DISPLAY "SWITCH ON" END-IF
           IF SW-DOWN DISPLAY "SWITCH OFF" END-IF.
