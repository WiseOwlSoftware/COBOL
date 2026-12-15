      *>--- conformance-case
      *> id: w85_pb7151_pin_switch_status
      *> rules: [1985-GR-VI.6.3.1.4-p2, 1985-SR-VI.6.23.3-5,
      *>     1985-GR-VI.6.23.4-6]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7151: NOT PORTABLE. The three rows are
      *> implementor-only (the refuter upheld each): an external switch
      *> is "defined and named by the implementor" (§1985:C.2 item 5),
      *> so every program that tests or sets one writes an
      *> implementor-name. "The result of the test is true if the
      *> switch is set to the specified position corresponding to
      *> condition-name-1" (§1985:VI.6.3.1.4 p2). A format 3 SET's
      *> mnemonic-name "must be associated with an external switch, the
      *> status of which can be altered. The implementor defines which
      *> external switches can be referenced by the SET statement"
      *> (§1985:VI.6.23.3 SR5), and the SET makes each condition-name
      *> of the switch "reflect an on status if the ON phrase is
      *> specified, or an off status if the OFF phrase is specified"
      *> (§1985:VI.6.23.4 GR6).
      *> This test pins WiseOwl's own switches (docs/conformance
      *> DOC-A.1-191): the switch-names are SWITCH-0 through SWITCH-36
      *> and UPSI-0 through UPSI-7, every one may be referenced by the
      *> SET statement, and the external facility that gives a switch
      *> its first status is the environment variable COBOL_<name>,
      *> hyphens as underscores (COBOL_SWITCH_36, COBOL_UPSI_7): ON, 1
      *> or TRUE means on, anything else or absent means off, read at
      *> the first interrogation, and a later SET governs for the rest
      *> of the run unit. The suite runs the test with neither variable
      *> set, so both switches start off. Expected: A, the first test of
      *> each switch, shows it off (the ON condition-name false, the OFF
      *> one true); B, after SET ... TO ON, shows it on; C, after SET
      *> ... TO OFF, off again. Each leg can fail: a switch that starts
      *> on, or reads the other family's variable, fails A; a SET that
      *> changes nothing, or a pair of condition-names both true or
      *> both false, fails B or C; a refused UPSI-7 or SWITCH-36 (a
      *> switch SET may not alter) fails the compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PSWS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-36 IS SW-A
               ON STATUS IS A-ON OFF STATUS IS A-OFF
           UPSI-7 IS SW-B
               OFF STATUS IS B-OFF ON STATUS IS B-ON.
       PROCEDURE DIVISION.
       P0.
           PERFORM SHOW-A.
           PERFORM SHOW-B.
           SET SW-A TO ON.
           SET SW-B TO ON.
           PERFORM SHOW-A.
           PERFORM SHOW-B.
           SET SW-A SW-B TO OFF.
           PERFORM SHOW-A.
           PERFORM SHOW-B.
           STOP RUN.
       SHOW-A.
           IF A-ON AND NOT A-OFF
               DISPLAY "SWITCH-36 ON"
           ELSE
               IF A-OFF AND NOT A-ON
                   DISPLAY "SWITCH-36 OFF"
               ELSE
                   DISPLAY "SWITCH-36 BOTH OR NEITHER"
               END-IF
           END-IF.
       SHOW-B.
           IF B-ON AND NOT B-OFF
               DISPLAY "UPSI-7 ON"
           ELSE
               IF B-OFF AND NOT B-ON
                   DISPLAY "UPSI-7 OFF"
               ELSE
                   DISPLAY "UPSI-7 BOTH OR NEITHER"
               END-IF
           END-IF.
