      *>--- conformance-case
      *> id: inner-group-of-a-strong-type-ref-modified
      *> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1,
      *>    2002-SR-8.4.2.3.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inner-group-of-a-strong-type-ref-modified-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.2 SR1 admits, of the group items, "a group item
      *> that is not strongly-typed"; §2014:8.4.2.3.2 SR1 and
      *> §2023:8.4.3.3.3 SR1 "a group item that is neither a
      *> strongly-typed group nor a variable-length group". SG has no
      *> TYPE clause of its own. It is strongly typed, because "The item
      *> is subordinate to a group item described with the TYPE clause
      *> that references a type declaration specifying the STRONG
      *> phrase" (§2023:8.5.3.1).
      *> Fails if a compiler looks for the TYPE clause at SG alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INGSTRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 SX PIC X(2).
          05 SG.
             10 SA PIC X(4).
       01 S1 TYPE TS.
       01 R PIC X(2) VALUE "--".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO SA OF S1.
<<         MOVE SG OF S1 (1:2) TO R.
           DISPLAY R.
           STOP RUN.
