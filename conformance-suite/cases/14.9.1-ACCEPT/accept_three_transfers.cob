      *>--- conformance-case
      *> id: accept_three_transfers
      *> rules: [GR-14.9.1.4-4, 2014-GR-14.9.1.3-4, 2002-GR-14.8.1.3-4,
      *>    1985-GR-VI.6.5.4-4]
      *> accept: {from: 85}
      *> stdin: accept_three_transfers.in
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR4 a) (the other editions say the same): if the
      *> size of the receiving data item "(or of the portion of the
      *> receiving data item not yet currently occupied by transferred
      *> data) exceeds the size of the transferred data, the transferred
      *> data is stored aligned to the left in the receiving data item
      *> (or the portion of the receiving data item not yet occupied),
      *> and additional data is requested."
      *> X has 200 characters and each line of the input 80. After two
      *> transfers 40 positions are not yet occupied, so data is
      *> requested a second time; of the third line the leftmost 40
      *> characters are stored.
      *> Fails if additional data is requested once only: the last 40
      *> positions then keep their periods or hold spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031AC3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X(200) VALUE ALL ".".
       01 R REDEFINES G.
          05 PART-1 PIC X(80).
          05 PART-2 PIC X(80).
          05 PART-3 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X.
           DISPLAY PART-1.
           DISPLAY PART-2.
           DISPLAY PART-3.
           STOP RUN.
