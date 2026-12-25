      *>--- conformance-case
      *> id: r85-set-external-switch
      *> rules: [1985-FMT-VI.6.23.2, 1985-GR-VI.6.23.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.2, format 3: SET { { mnemonic-name-1 } ... TO {
      *> ON | OFF } } ... GR6: "The status of each external switch
      *> associated with the specified mnemonic-name-1 is modified such
      *> that the truth value resultant from evaluation of a
      *> condition-name associated with that switch will reflect an on
      *> status if the ON phrase is specified, or an off status if the
      *> OFF phrase is specified."
      *> The third and the fourth statement name the switch twice: the
      *> last pair decides. In the fifth and the sixth, mnemonic-name-1 is
      *> repeated before one TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW
               ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       P1.
           SET SW TO ON.
           PERFORM SHOW-SW.
           SET SW TO OFF.
           PERFORM SHOW-SW.
           SET SW TO OFF SW TO ON.
           PERFORM SHOW-SW.
           SET SW TO ON SW TO OFF.
           PERFORM SHOW-SW.
           SET SW SW TO ON.
           PERFORM SHOW-SW.
           SET SW SW TO OFF.
           PERFORM SHOW-SW.
           STOP RUN.
       SHOW-SW.
           IF SW-ON DISPLAY "ON".
           IF SW-OFF DISPLAY "OFF".
