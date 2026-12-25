      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-condition
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a name that is not
      *>    declared for the program is found at compile time"}
      *> control: SR-8_4_6_1-p4-mnemonic-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". The marked line
      *> of CFGTWO references the condition-name ON-ONE, which CFGONE
      *> declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV-ONE
           SUITE-SWITCH IS SW-ONE ON STATUS IS ON-ONE
               OFF STATUS IS OFF-ONE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DEVICE" UPON DEV-ONE
           IF ON-ONE OR OFF-ONE DISPLAY "SWITCH" END-IF
           CALL "CFGTWO"
           STOP RUN.
       END PROGRAM CFGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV-TWO
           SUITE-SWITCH IS SW-TWO ON STATUS IS ON-TWO
               OFF STATUS IS OFF-TWO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DEVICE" UPON DEV-TWO
<<         IF ON-ONE OR OFF-TWO DISPLAY "SWITCH" END-IF
           GOBACK.
       END PROGRAM CFGTWO.
