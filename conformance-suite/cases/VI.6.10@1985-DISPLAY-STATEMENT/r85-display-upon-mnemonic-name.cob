      *>--- conformance-case
      *> id: r85-display-upon-mnemonic-name
      *> rules: [1985-FMT-VI.6.10.2, 2002-FMT-14.8.10.1,
      *>    2014-FMT-14.9.10.1, FMT-14.9.11.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.2: DISPLAY { identifier-1 | literal-1 } ... [
      *> UPON mnemonic-name-1 ] [ WITH NO ADVANCING ].
      *> The statements write UPON the mnemonic-name of the standard
      *> display device, with and without the word WITH, which is
      *> optional. GR8 and GR9: the device goes to the next line after
      *> a DISPLAY without the phrase NO ADVANCING, and only then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "AB" X UPON DEV.
           DISPLAY "E" UPON DEV WITH NO ADVANCING.
           DISPLAY X "F" UPON DEV NO ADVANCING.
           DISPLAY "G" UPON DEV.
           STOP RUN.
