      *>--- conformance-case
      *> id: constant_from_a_variable_redefined_after_off
      *> rules: [GR-7.3.11.4-2, SR-13.10.3-8, 2014-GR-7.3.9.3-2,
      *>    2014-SR-13.10.2-8, 2002-GR-7.2.9.3-2, 2002-SR-13.9.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.4 GR2 (§2014:7.3.9.3, §2002:7.2.9.3): following a
      *> DEFINE directive with the OFF phrase, the name "shall not be
      *> used except in a defined condition unless it is redefined in a
      *> subsequent DEFINE directive." Here it is redefined, and the
      *> constant entry takes the value of the new definition.
      *> The control of pb1368-constant-from-after-define-off.
       >>DEFINE X AS 1
       >>DEFINE X AS OFF
       >>DEFINE X AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM X.
       01 C PIC 9 VALUE K.
       PROCEDURE DIVISION.
           IF C = 2
               DISPLAY "TWO"
           ELSE
               DISPLAY "NOT TWO"
           END-IF
           STOP RUN.
