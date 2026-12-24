      *>--- conformance-case
      *> id: suite14_corresponding_elementary_to_group
      *> rules: [GR-14.7.6-2, 2014-GR-14.7.5-2, 2002-GR-14.6.5-2,
      *>    1985-GR-VI.6.4.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.7.5 GR2: "at least one of the data items is an
      *> elementary data item and the resulting move is valid according
      *> to the rules for the MOVE statement"
      *> A is elementary in the sending group and a group in the
      *> receiving one, B the other way round. One of the pair being
      *> elementary is enough, so both are moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1SR278P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1.
          05 A PIC XX VALUE "AB".
          05 B.
             10 B1 PIC X VALUE "P".
             10 B2 PIC X VALUE "Q".
       01 D2.
          05 A.
             10 A1 PIC X VALUE "1".
             10 A2 PIC X VALUE "2".
          05 B PIC XX VALUE "34".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORRESPONDING D1 TO D2
           DISPLAY A2 A1
           DISPLAY B OF D2
           STOP RUN.
