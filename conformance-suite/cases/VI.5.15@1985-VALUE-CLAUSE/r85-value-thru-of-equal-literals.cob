      *>--- conformance-case
      *> id: r85-value-thru-of-equal-literals
      *> rules: [1985-GR-VI.5.15.5-2, 2002-SR-13.16.61.2-18,
      *>    2014-SR-13.18.63.2-21, SR-13.18.63.3-26]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: r85-value-thru-of-equal-literals-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR2: "Wherever the THRU phrase is used,
      *> literal-2 must be less than literal-3."
      *> The later editions keep the rule for numeric literals
      *> (§2002:13.16.61.2 SR18, §2014:13.18.63.2 SR21, §2023:13.18.63.3
      *> SR26).
      *> Literal-2 is equal to literal-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VTEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 6.
<<         88  C VALUE 5 THRU 5.
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           STOP RUN.
