      *>--- conformance-case
      *> id: 1985-SR-XIV_3_6_3-4
      *> rules: [1985-SR-XIV.3.6.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIV_3_6_3-4-control
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> §1985:XIV.3.6.3 SR4. The word after ADVANCING in the marked
      *> SEND statement is defined nowhere: the program has no SPECIAL-
      *> NAMES paragraph, in which a mnemonic-name is defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDMNU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING UNDEFD
           END-IF
           DISPLAY "DONE".
           STOP RUN.
