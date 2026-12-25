      *>--- conformance-case
      *> id: usage-index-received-from-a-queue
      *> rules: [1985-SR-VI.5.14.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: usage_alphanumeric_item_received_from_a_queue
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> IX is an index data item, and RECEIVE C1 MESSAGE INTO IX names
      *> it: a place that the list of the rule does not hold. The
      *> statement is never executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XSQ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 GO-NOW PIC X VALUE "N".
       01 Q1 PIC X(12).
       COMMUNICATION SECTION.
       CD C1 FOR INPUT SYMBOLIC QUEUE IS Q1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
<<             RECEIVE C1 MESSAGE INTO IX
           END-IF
           DISPLAY "DONE"
           STOP RUN.
