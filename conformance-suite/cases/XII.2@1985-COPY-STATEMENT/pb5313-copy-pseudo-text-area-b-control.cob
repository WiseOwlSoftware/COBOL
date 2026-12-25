      *>--- conformance-case
      *> id: pb5313-copy-pseudo-text-area-b-control
      *> rules: [1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [PB5313LA.cpy]
      *> source-format: fixed
      *>---
      *> The control of pb5313-copy-pseudo-text-area-b: pseudo-text-2
      *> begins in area A, so the paragraph header P-1 does too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5313BK.
       PROCEDURE DIVISION.
       P0.
           PERFORM P-1.
           STOP RUN.
           COPY PB5313LA REPLACING ==XX== BY
       ==P-1==.
