      *>--- conformance-case
      *> id: usage_alphanumeric_item_received_from_a_queue
      *> rules: [1985-SR-VI.5.14.3-5]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of usage-index-received-from-a-queue: the same
      *> program with the violation removed (the receiving item is
      *> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C227.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX PIC X(8) VALUE "HELLO".
       01 GO-NOW PIC X VALUE "N".
       01 Q1 PIC X(12).
       COMMUNICATION SECTION.
       CD C1 FOR INPUT SYMBOLIC QUEUE IS Q1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
               RECEIVE C1 MESSAGE INTO IX
           END-IF
           DISPLAY "DONE"
           STOP RUN.
