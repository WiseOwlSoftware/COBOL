      *>--- conformance-case
      *> id: g2-type-circular-reference
      *> rules: [2002-GR-13.16.55.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR1 - "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had been
      *> coded in place of the TYPE clause", and its NOTE: "This rule,
      *> in combination with the syntax rules for this clause,
      *> prohibits direct or indirect circular reference." T1 contains
      *> T2 and T2 contains T1, so neither has a description to put in
      *> place. No item references them: the fault is in the
      *> declarations. The syntax rule that says so begins in
      *> COBOL-2014 (§2014:13.18.58.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYCIRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 A TYPE T2.
       01 T2 TYPEDEF.
          05 B TYPE T1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
