      *>--- conformance-case
      *> id: flag_85_all_standard_1
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_85_standard_1_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR4 (§2014:7.3.12.3 GR4) a: "ALL: All of the
      *> options apply." ALL applies every option, here STANDARD-1. The
      *> marked line is one that no other option flags.
      *> Fails if ALL leaves the option out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF28.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A0 IS NATIVE
       >>FLAG-85 ALL ON
<<         ALPHABET A1 IS STANDARD-1
           .
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           STOP RUN.
