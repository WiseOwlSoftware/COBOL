      *>--- conformance-case
      *> id: pb5846-sr4-linkage-subscript-not-referenceable
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4,
      *>    1985-GR-X.5.1-4]
      *> flag: {kind: syntax, at: {from: 85}, why: "the header, the
      *>    linkage section and the reference are all written in the
      *>    source element"}
      *> control: pb5846-sr4-linkage-using-operand-position
      *> source-format: fixed
      *>---
      *> §1985:X.5.1 GR4 (cite.py --check: OK): Linkage items may be
      *> referenced within the Procedure Division "if, and only if"
      *> they meet the rule's legs; §2023:13.7.3 SR4 is the same rule.
      *> L2 is in no leg (it is no USING operand, no subordinate of
      *> one, no redefinition or renaming of one), and a data-name
      *> written as a subscript is a reference within the Procedure
      *> Division (kb/Work PB5846). L2-N is subordinate to L2, which is
      *> no operand of the header; the control names L2 in USING.
      *> Fails if only level 1 items are looked at, or only the operands
      *> of statements and not their subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846XS" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
<<         DISPLAY L1-E (L2-N).
           EXIT PROGRAM.
       END PROGRAM PB5846XS.
       END PROGRAM PB5846XA.
