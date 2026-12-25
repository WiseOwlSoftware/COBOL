      *>--- conformance-case
      *> id: usage_alphanumeric_item_sent_to_a_queue
      *> rules: [1985-SR-VI.5.14.3-5]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of usage-index-sent-to-a-queue: the same program
      *> with the violation removed (the sending item is alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C226.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX PIC X(8) VALUE "HELLO".
       01 GO-NOW PIC X VALUE "N".
       01 L1 PIC 9(4).
       COMMUNICATION SECTION.
       CD C1 FOR OUTPUT TEXT LENGTH IS L1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
               SEND C1 FROM IX WITH EMI
           END-IF
           DISPLAY "DONE"
           STOP RUN.
