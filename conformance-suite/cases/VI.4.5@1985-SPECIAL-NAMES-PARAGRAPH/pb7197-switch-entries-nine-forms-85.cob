      *>--- conformance-case
      *> id: pb7197-switch-entries-nine-forms-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. It writes SWITCH-1 to SWITCH-9, implementor-names
      *>   (§1985:C.2 item 12), and an external switch is "defined and
      *>   named by the implementor" (§1985:C.2 item 5), so no
      *>   conforming implementation is bound to accept them.
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): nine implementor-name entries
      *> that write the IS of the mnemonic-name phrase, ON and OFF in
      *> either order, either alone, and the words STATUS and IS of each
      *> phrase written and omitted in turn; then three ALPHABET clauses
      *> written with and without IS. STATUS and IS are optional words
      *> of the format (not underlined on the printed page).
      *> §1985:VI.4.5.4 GR2: "the on status and/or off status of that
      *> switch may be associated with condition-names. The status of that
      *> switch may be interrogated by testing these condition-names",
      *> GR3: the status "may be altered by execution of a format 3 SET
      *> statement" naming the mnemonic-name. §1985:VI.6.3.1.4: the test
      *> "is true if the switch is set to the specified position
      *> corresponding to condition-name-1".
      *> Expected: SW1 is set on and its on-condition is true, then set
      *> off and it is false; a switch with both condition-names is on
      *> or off, so exactly one of its two is true; a switch with one
      *> condition-name has that condition either true or false.
      *> §1985:VI.4.5.4 GR4a: STANDARD-1 is the code of X3.4-1977, in
      *> which "A" precedes "B"; AL1 is the program collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWNINE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL1.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON IS S1-ON
           SWITCH-2 ON C2-ON OFF STATUS C2-OFF
           SWITCH-3 ON STATUS C3-ON OFF C3-OFF
           SWITCH-4 OFF STATUS IS C4-OFF ON IS C4-ON
           SWITCH-5 ON STATUS IS C5-ON
           SWITCH-6 OFF IS C6-OFF ON STATUS C6-ON
           SWITCH-7 OFF C7-OFF ON STATUS IS C7-ON
           SWITCH-8 ON STATUS IS C8-ON OFF IS C8-OFF
           SWITCH-9 OFF C9-OFF ON C9-ON
           ALPHABET AL1 STANDARD-1
           ALPHABET AL2 STANDARD-1
           ALPHABET AL3 IS STANDARD-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LA PIC X VALUE "A".
       01 LB PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           SET SW1 TO ON.
           IF S1-ON DISPLAY "SW1 ON".
           SET SW1 TO OFF.
           IF NOT S1-ON DISPLAY "SW1 OFF".
           IF (C2-ON AND NOT C2-OFF) OR (C2-OFF AND NOT C2-ON)
               DISPLAY "SWITCH-2 ONE".
           IF (C3-ON AND NOT C3-OFF) OR (C3-OFF AND NOT C3-ON)
               DISPLAY "SWITCH-3 ONE".
           IF (C4-ON AND NOT C4-OFF) OR (C4-OFF AND NOT C4-ON)
               DISPLAY "SWITCH-4 ONE".
           IF C5-ON OR NOT C5-ON DISPLAY "SWITCH-5 TESTED".
           IF (C6-ON AND NOT C6-OFF) OR (C6-OFF AND NOT C6-ON)
               DISPLAY "SWITCH-6 ONE".
           IF (C7-ON AND NOT C7-OFF) OR (C7-OFF AND NOT C7-ON)
               DISPLAY "SWITCH-7 ONE".
           IF (C8-ON AND NOT C8-OFF) OR (C8-OFF AND NOT C8-ON)
               DISPLAY "SWITCH-8 ONE".
           IF (C9-ON AND NOT C9-OFF) OR (C9-OFF AND NOT C9-ON)
               DISPLAY "SWITCH-9 ONE".
           IF LA < LB DISPLAY "A BEFORE B".
           STOP RUN.
