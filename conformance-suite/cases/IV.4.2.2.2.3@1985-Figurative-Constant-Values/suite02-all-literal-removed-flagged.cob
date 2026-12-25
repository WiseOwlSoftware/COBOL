      *>--- conformance-case
      *> id: suite02-all-literal-removed-flagged
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-all-literal-removed-flagged-control
      *> constructs: [all-literal-multichar-numeric-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2: "Associating the figurative
      *> constant ALL literal where the length of the literal is
      *> greater than one with a data item that is numeric or numeric
      *> edited is an obsolete feature"
      *> §2002:8.3.1.2.5.2 SR3: "If the length of literal-1 is greater
      *> than one, it is not permitted to be associated with a numeric
      *> or numeric-edited item." The line
      *> whose sequence number area reads << writes the
      *> multi-character ALL literal moved to a numeric item, the one
      *> violation at 2002; it is legal at 85, where the same program
      *> is the 85 test of that rule. Its control
      *> suite02-all-literal-removed-flagged-control moves an ALL
      *> literal of one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2ALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       P0.
<<         MOVE ALL "12" TO N.
           DISPLAY "DONE".
           STOP RUN.
