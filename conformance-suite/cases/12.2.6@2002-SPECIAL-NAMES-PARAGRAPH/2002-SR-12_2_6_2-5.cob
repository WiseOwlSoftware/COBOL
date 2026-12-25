      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-5
      *> rules: [2002-SR-12.2.6.2-5, 2014-SR-12.3.6.2-5, SR-12.3.7.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_switch_mnemonic_in_set
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR5: "Mnemonic-name-1 may be specified only in
      *> a SET statement." The same rule stands in §2014:12.3.6.2 and
      *> §2023:12.3.7.3.
      *> The mnemonic-name of an external switch is written in WRITE
      *> ADVANCING, which takes the mnemonic-name of a feature-name.
      *> Fails if WRITE takes any mnemonic-name of the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "SR5W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTF.
           MOVE "X" TO PR.
<<         WRITE PR AFTER ADVANCING SW1.
           CLOSE PRTF.
           DISPLAY "DONE".
           STOP RUN.
