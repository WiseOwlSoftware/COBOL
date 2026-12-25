      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-mnemonic-control
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". CFGONE and
      *> CFGTWO follow one another and neither contains the other; each
      *> references only its own names. A switch is on or off, so each
      *> program shows SWITCH.
      *> The control of SR-8_4_6_1-p4-mnemonic and
      *> SR-8_4_6_1-p4-condition.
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
           IF ON-TWO OR OFF-TWO DISPLAY "SWITCH" END-IF
           GOBACK.
       END PROGRAM CFGTWO.
