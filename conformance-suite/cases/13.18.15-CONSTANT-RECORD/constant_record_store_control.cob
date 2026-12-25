      *>--- conformance-case
      *> id: constant_record_store_control
      *> rules: [2014-GR-13.18.15-p1, GR-8.6.4-p13, 2014-GR-8.6.3-p13,
      *>    GR-13.18.15.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of constant-record-store: an item of the constant
      *> record is the sending item, and the receiving item is of
      *> another record. The constant record keeps its initial state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGKC04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG CONSTANT RECORD.
          05 CFG-TAG PIC X(4) VALUE "COBL".
       01 W-TAG PIC X(4) VALUE "WORK".
       PROCEDURE DIVISION.
       MAIN.
           MOVE CFG-TAG TO W-TAG.
           DISPLAY "W=" W-TAG " C=" CFG-TAG.
           STOP RUN.
