      *>--- conformance-case
      *> id: suite02-alter-removed-control
      *> rules: [FMT-14.9.17.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-alter-removed-flagged: the program
      *> without the ALTER statement; GO TO names its procedure-name,
      *> so no ALTER is needed. It displays REACHED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2ALC.
       PROCEDURE DIVISION.
       P0.
           GO TO P3.
       P1.
           GO TO P2.
       P2.
           DISPLAY "NOT ALTERED".
           STOP RUN.
       P3.
           DISPLAY "REACHED".
           STOP RUN.
