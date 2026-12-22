      *>--- conformance-case
      *> id: suite02-value-all-zeros-condition-name-flagged
      *> rules: [2002-SR-8.3.1.2.5.2-1, 2014-SR-8.3.1.2.5.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite02-value-all-zeros-condition-name-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.2 SR1a: "If the literal is restricted to a
      *> numeric literal, the only figurative constant permitted is
      *> ZERO (ZEROS, ZEROES) without the ALL phrase."
      *> §2002:13.16.61.2 SR2: "If the category of the subject of the
      *> entry is numeric, all literals in the VALUE clause shall be
      *> numeric"
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the VALUE clause of a condition-name of a
      *> numeric item that names ALL ZEROS; it is legal at 85, where
      *> the same program is the 85 test of that rule. Its control
      *> suite02-value-all-zeros-condition-name-control is the program
      *> with the figurative constant ZEROS written without the ALL
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3ALZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G PIC 9(4).
<<         88  G-ZE VALUE ALL ZEROS.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
