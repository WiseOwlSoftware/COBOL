      *>--- conformance-case
      *> id: usage-index-sent-to-a-queue
      *> rules: [1985-SR-VI.5.14.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: usage_alphanumeric_item_sent_to_a_queue
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> IX is an index data item, and SEND C1 FROM IX WITH EMI names
      *> it: a place that the list of the rule does not hold. The
      *> statement is never executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XSQ1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 GO-NOW PIC X VALUE "N".
       01 L1 PIC 9(4).
       COMMUNICATION SECTION.
       CD C1 FOR OUTPUT TEXT LENGTH IS L1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
<<             SEND C1 FROM IX WITH EMI
           END-IF
           DISPLAY "DONE"
           STOP RUN.
