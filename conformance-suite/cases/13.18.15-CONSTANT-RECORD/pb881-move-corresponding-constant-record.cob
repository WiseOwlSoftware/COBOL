*>--- conformance-case
*> id: pb881-move-corresponding-constant-record
*> rules: [GR-13.18.15.1-p1, SR-13.18.15.3-2, 2014-SR-13.18.15.2-2, 2014-GR-13.18.15-p1,
*>    2014-SR-14.9.24.2-13, SR-14.9.25.3-13]
*> flag: {kind: syntax, at: {from: 2014}, why: "the receiving operand of the MOVE statement is a constant record, which the source text shows"}
*> control: pb881-move-corresponding-constant-record-ok
*> source-format: free
*>---
      *> §2023:13.18.15.3 SR2: "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the subject
      *> of the entry shall be specified as a receiving data item."
      *> (§2014:13.18.15.2 SR2 says the same.)
      *> This leg: the subject of the entry receives a MOVE CORRESPONDING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 F1 PIC X(3) VALUE "new".
       01 CG CONSTANT RECORD.
          05 F1 PIC X(3) VALUE "old".
       PROCEDURE DIVISION.
       MAIN.
           MOVE CORRESPONDING S TO CG *> <<
           STOP RUN.
