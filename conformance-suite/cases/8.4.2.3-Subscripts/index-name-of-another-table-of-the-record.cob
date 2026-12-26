      *>--- conformance-case
      *> id: index-name-of-another-table-of-the-record
      *> rules: [SR-8.4.2.3.3-4, 2014-SR-8.4.1.2.2-4,
      *>    2002-SR-8.4.1.2.2-4, 1985-SR-IV.4.3.8.2.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: index-name-of-another-table-of-the-record-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR4 (§2014:8.4.1.2.2 SR4, §2002:8.4.1.2.2 SR4):
      *> "Index-name-1 shall correspond to a data description entry in
      *> the hierarchy of the table being referenced that contains an
      *> INDEXED BY phrase specifying that index-name." IB is the index
      *> of TB. TA and TB stand side by side in one record, so TB is not
      *> in the hierarchy of TA.
      *> Fails if a compiler admits each index-name of the same record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOTHTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 TA PIC X OCCURS 3 TIMES INDEXED BY IA.
          05 TB PIC X OCCURS 3 TIMES INDEXED BY IB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abcdef" TO R.
           SET IA TO 2.
           SET IB TO 2.
<<         MOVE "X" TO TA (IB).
           DISPLAY R.
           STOP RUN.
