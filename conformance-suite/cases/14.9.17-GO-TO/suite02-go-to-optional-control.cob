      *>--- conformance-case
      *> id: suite02-go-to-optional-control
      *> rules: [FMT-14.9.17.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-go-to-optional-flagged: the program
      *> without it: the GO TO of the paragraph names its procedure-
      *> name. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2GTC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
           GO TO P0.
