      *>--- conformance-case
      *> id: pb5846-linkage-refmod-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the USING phrase and the
      *>    reference both stand in the source text of the called program"}
      *> control: pb5846-linkage-using-operand-position
      *>---
      *> §1985:X.5.1 GR4: "Data items defined in the Linkage Section of
      *> the called program may be referenced within the Procedure
      *> Division of that program if, and only if, they satisfy one of
      *> the following conditions"
      *> L2-N, written as a reference-modification position, belongs to
      *> L2, which is no operand of the USING phrase. The control names
      *> L2 in the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846R" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
<<         DISPLAY L1 (L2-N:1).
           EXIT PROGRAM.
       END PROGRAM PB5846R.
       END PROGRAM PB5846B.
