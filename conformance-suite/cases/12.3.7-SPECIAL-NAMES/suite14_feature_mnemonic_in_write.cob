      *>--- conformance-case
      *> id: suite14_feature_mnemonic_in_write
      *> rules: [SR-12.3.7.3-6, GR-8.3.2.3.8-p1, GR-8.3.2.2.16-p1,
      *>    SR-14.9.51.3-16, 2014-SR-12.3.6.2-6, 2014-SR-14.9.47.2-16,
      *>    2002-SR-12.2.6.2-6, 2002-SR-14.8.47.2-16,
      *>    2014-GR-8.3.1.1.2.7-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR6: "Mnemonic-name-2 may be specified only in
      *> the WRITE statement." The mnemonic-name of a feature-name is
      *> the operand of ADVANCING; the statement is accepted and its
      *> record written. What the feature does to the page is the
      *> implementor's.
      *> §2014:8.3.1.1.2.7: "A feature-name identifies a feature of an
      *> input-output device." A compiler that takes the name for
      *> another kind of system-name refuses the ADVANCING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLFEAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOP-LINE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PLFEAT.DAT" FILE STATUS IS FS.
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
           WRITE R AFTER ADVANCING TOP-LINE
           IF FS (1:1) = "0" DISPLAY "WRITTEN"
           ELSE DISPLAY "NOT WRITTEN" END-IF
           CLOSE F
           STOP RUN.
