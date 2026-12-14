      *>--- conformance-case
      *> id: pb7028_external_switch_85
      *> rules: [1985-GR-IV.4.5-p1, 1985-SR-IV.4.2.2.1.1-L2.8]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes the external switch
      *>   SWITCH-1, an implementor-name (§1985:C.2 item 12), and an
      *>   external switch is "defined and named by the implementor"
      *>   (§1985:C.2 item 5); the external switch the test shows
      *>   reaches a switch only through such a name, so no conforming
      *>   implementation is bound to accept it.
      *> kb/Work PB7028: §1985:IV.4.5 p1 (cite.py: OK): "An external
      *> switch is a hardware or software device, defined and named by
      *> the implementor, which is used to indicate that one of two
      *> alternate states exists. These alternate states are referred
      *> to as the on status and the off status of the associated
      *> external switch." The SPECIAL-NAMES paragraph names the
      *> switch with a mnemonic-name and gives its two statuses
      *> condition-names (the SPECIAL-NAMES paragraph, §1985:VI.4.5;
      *> SWITCH-1 is the name both WiseOwl and GnuCOBOL give the first
      *> external switch). The word SW1 is a mnemonic-name, which
      *> "assigns a user-defined word to an implementor-name"
      *> (§1985:IV.4.2.2.1.1.2, cite.py: OK). The SET statement sets
      *> the switch to the on status or the off status.
      *> The switch SWITCH-1 is named SW1, with the condition-names
      *> SW1-ON and SW1-OFF for its two statuses. The program sets it
      *> to ON and tests the two condition-names, then sets it to OFF
      *> and tests them again. The external switches are the
      *> implementor's to define (§1985:VI.4.5.4 GR3); SWITCH-1 is
      *> common to the two compilers measured. Which status the switch
      *> holds at the start belongs to the external facility and is not
      *> read. Derivation: after SET SW1 TO ON the on-status condition
      *> is true and the off-status condition false: A shows ON, and the
      *> off test shows nothing. After SET SW1 TO OFF the off-status
      *> condition is true: B shows OFF. How it can fail: a compiler
      *> that keeps one status after the SET, or makes both conditions
      *> true or both false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SWT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO ON.
           IF SW1-ON DISPLAY "A ON".
           IF SW1-OFF DISPLAY "A BOTH".
           SET SW1 TO OFF.
           IF SW1-OFF DISPLAY "B OFF".
           IF SW1-ON DISPLAY "B BOTH".
           STOP RUN.
