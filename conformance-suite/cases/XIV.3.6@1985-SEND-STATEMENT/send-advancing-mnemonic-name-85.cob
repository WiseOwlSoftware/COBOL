      *>--- conformance-case
      *> id: send-advancing-mnemonic-name-85
      *> rules: [1985-FMT-XIV.3.6.2, 1985-SR-XIV.3.6.3-4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR4: "The mnemonic-name is defined in the
      *> SPECIAL-NAMES paragraph in the Environment Division."
      *> The SPECIAL-NAMES paragraph associates TOP-LINE with a feature
      *> the implementor specifies; the harness supplies one that SEND
      *> accepts. The two SEND statements, one with AFTER and one with
      *> BEFORE, stand in a paragraph that is not executed, because the
      *> destinations known to the message control system are the
      *> implementor's. The program is translated and shows its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDMNEMO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SEND-FEATURE IS TOP-LINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS CNT
           TEXT LENGTH IS LEN
           STATUS KEY IS STAT
           ERROR KEY IS ERR
           SYMBOLIC DESTINATION IS DEST.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "TRANSLATED".
           STOP RUN.
       NOT-EXECUTED.
           SEND COUT FROM MSG WITH EMI AFTER ADVANCING TOP-LINE.
           SEND COUT FROM MSG WITH EMI BEFORE ADVANCING TOP-LINE.
