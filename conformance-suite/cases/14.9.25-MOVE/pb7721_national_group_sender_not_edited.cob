*>--- conformance-case
*> id: pb7721_national_group_sender_not_edited
*> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7721NG.
      *> 14.9.25.4 GR6 (2002 14.8.24.3 GR4, 2014 14.9.24.3 GR6): "When a national group item
      *> is referenced in a MOVE statement, no editing or de-editing takes place."
      *> GR6 a) still aligns and space-fills the receiver, so the four characters of the
      *> group stand in the leftmost four of the six positions of NN/NNN and no slant is
      *> inserted: "1234  ".
      *> The controls edit: an elementary national sender of the same content is no group
      *> item (GR6 a), "12/34 "), and neither is a national group receiver (its own
      *> characters, "1234", from the elementary item).
      *> Each leg fails if the sender's group is taken for an elementary national item
      *> in every respect, or if the insertion is dropped for every national sender.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(2) VALUE N"12".
          05 NG2 PIC N(2) VALUE N"34".
       01 NX PIC N(4) VALUE N"1234".
       01 NE PIC NN/NNN.
       01 NJ PIC NN/NNN.
       01 NO-GROUP PIC N(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE NG TO NE.
           DISPLAY "GROUP [" NE "]".
           MOVE NX TO NE.
           DISPLAY "ELEMENTARY [" NE "]".
           MOVE NG TO NE NJ NO-GROUP.
           DISPLAY "THREE [" NE "][" NJ "][" NO-GROUP "]".
           MOVE NX TO NG.
           DISPLAY "INTO GROUP [" NG "]".
           STOP RUN.
