      *>--- conformance-case
      *> id: pb7029-external-switches-85
      *> rules: [1985-GR-VI.4.5.4-2, 1985-GR-VI.4.5.4-3, 1985-GR-IV.4.2.2.1.1-10,
      *>    2014-FMT-12.3.6.1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes the external switch
      *>   SWITCH-1, an implementor-name (§1985:C.2 item 12), and an
      *>   external switch is "defined and named by the implementor"
      *>   (§1985:C.2 item 5); each switch the test sets and tests
      *>   reaches a switch only through such a name, so no conforming
      *>   implementation is bound to accept it.
      *> §1985:VI.4.5.4 GR2, "If implementor-name-1 references an external switch, the on status and/or off
      *> status of that switch may be associated with condition-names. The status of that switch may be
      *> interrogated by testing these condition-names", and GR3, "the status of that switch may be
      *> altered by execution of a format 3 SET statement which specifies as its operand the
      *> mnemonic-name associated with that switch". §1985:VI.4.5.3 SR1, such a mnemonic-name "may be
      *> specified only in the SET statement", as it is here. §1985:VI.4.5.2 gives each switch its mnemonic-name with
      *> ON STATUS and OFF STATUS in either order, or one of them, or none, and IS optional before each.
      *> SWITCH-1 to SWITCH-9 are the switch names of both compilers under test (the implementor defines
      *> them, GR3); the program sets and tests only through the mnemonic-names, whose status the SET
      *> statement fixes, so no initial state is assumed. Expected: each setting is read back by the
      *> condition-names written for the switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSWITCH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF
           SWITCH-2 IS SW2 OFF STATUS IS SW2-OFF ON STATUS IS SW2-ON
           SWITCH-3 ON STATUS IS SW3-ON OFF STATUS IS SW3-OFF
           SWITCH-4 OFF STATUS IS SW4-OFF ON STATUS IS SW4-ON
           SWITCH-5 IS SW5 ON STATUS SW5-ON
           SWITCH-6 SW6 OFF STATUS SW6-OFF
           SWITCH-7 ON STATUS SW7-ON
           SWITCH-8 OFF STATUS SW8-OFF
           SWITCH-9 IS SW9 ON STATUS IS SW9-ON OFF STATUS SW9-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       P1.
           SET SW1 TO ON.
           IF SW1-ON AND NOT SW1-OFF DISPLAY "SW1 ON".
           SET SW1 TO OFF.
           IF SW1-OFF AND NOT SW1-ON DISPLAY "SW1 OFF".
           SET SW2 TO ON.
           IF SW2-ON AND NOT SW2-OFF DISPLAY "SW2 ON".
           SET SW2 TO OFF.
           IF SW2-OFF AND NOT SW2-ON DISPLAY "SW2 OFF".
           SET SW5 TO ON.
           IF SW5-ON DISPLAY "SW5 ON".
           SET SW5 TO OFF.
           IF NOT SW5-ON DISPLAY "SW5 OFF".
           SET SW6 TO OFF.
           IF SW6-OFF DISPLAY "SW6 OFF".
           SET SW6 TO ON.
           IF NOT SW6-OFF DISPLAY "SW6 ON".
           SET SW9 TO ON.
           IF SW9-ON AND NOT SW9-OFF DISPLAY "SW9 ON".
           SET SW9 TO OFF.
           IF SW9-OFF AND NOT SW9-ON DISPLAY "SW9 OFF".
           STOP RUN.
