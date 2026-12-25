      *>--- conformance-case
      *> id: suite02-pseudo-text-directive-line-flagged
      *> rules: [2002-SR-7.1.3.2-11, 2014-SR-7.2.3.2-10, SR-7.2.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite02-pseudo-text-directive-line-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.2 SR11: "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2."
      *> The line whose sequence number area reads << is the one
      *> violation, the line of pseudo-text-1 that begins with
      *> the compiler directive indicator; it is legal at 85, where the
      *> same program is the 85 test of that rule. Its control
      *> suite02-pseudo-text-directive-line-control is the program with
      *> that line holding text words, no directive indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3PTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
           REPLACE ==NEVERMATCHED
<<         >>SOURCE FORMAT IS FIXED
           == BY ==MOVE "HIT" TO W==.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
