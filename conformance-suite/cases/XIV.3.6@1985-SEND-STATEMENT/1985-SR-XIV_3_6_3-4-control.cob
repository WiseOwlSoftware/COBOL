      *>--- conformance-case
      *> id: 1985-SR-XIV_3_6_3-4-control
      *> rules: [1985-FMT-XIV.3.6.2]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> Control of 1985-SR-XIV_3_6_3-4: the message is advanced to a
      *> page, which needs no mnemonic-name.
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
               SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING PAGE
           END-IF
           DISPLAY "DONE".
           STOP RUN.
