      *>--- conformance-case
      *> id: suite14-device-mnemonic-in-write
      *> rules: [SR-12.3.7.3-7, 2014-SR-12.3.6.2-7,
      *>    2002-SR-12.2.6.2-7, SR-14.9.51.3-16, 2014-SR-14.9.47.2-16,
      *>    2002-SR-14.8.47.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_feature_mnemonic_in_write
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR7: "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." The mnemonic-name of a
      *> device-name is written in WRITE ADVANCING, which takes the
      *> mnemonic-name of a feature-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLDEVWR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PLDEVWR.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDE" TO R
<<         WRITE R AFTER ADVANCING DEV
           IF FS (1:1) = "0" DISPLAY "WRITTEN"
           ELSE DISPLAY "NOT WRITTEN" END-IF
           CLOSE F
           STOP RUN.
