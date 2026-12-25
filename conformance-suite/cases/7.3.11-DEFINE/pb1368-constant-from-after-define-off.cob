      *>--- conformance-case
      *> id: pb1368-constant-from-after-define-off
      *> rules: [GR-7.3.11.4-2, SR-13.10.3-8, 2014-GR-7.3.9.3-2,
      *>    2014-SR-13.10.2-8, 2002-GR-7.2.9.3-2, 2002-SR-13.9.2-8]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The entry
      *>    breaks SR8 of the constant entry in each edition"}
      *> control: constant_from_a_variable_redefined_after_off
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.4 GR2 (§2014:7.3.9.3, §2002:7.2.9.3): following a
      *> DEFINE directive with the OFF phrase, the name "shall not be
      *> used except in a defined condition unless it is redefined in a
      *> subsequent DEFINE directive." It is not redefined, and a
      *> constant entry uses it. A syntax rule of the constant entry
      *> forbids the same (§2023:13.10.3 SR8, §2014:13.10.2 SR8,
      *> §2002:13.9.2 SR8): it "shall be a compilation-variable-name for
      *> which the defined condition is currently true."
      *> Fails if the marked line is accepted in silence.
       >>DEFINE X AS 1
       >>DEFINE X AS OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 K CONSTANT FROM X.
       01 C PIC 9 VALUE K.
       PROCEDURE DIVISION.
           IF C = 2
               DISPLAY "TWO"
           ELSE
               DISPLAY "NOT TWO"
           END-IF
           STOP RUN.
