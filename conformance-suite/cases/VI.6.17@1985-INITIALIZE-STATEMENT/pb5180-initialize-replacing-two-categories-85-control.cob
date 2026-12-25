      *>--- conformance-case
      *> id: pb5180-initialize-replacing-two-categories-85-control
      *> rules: [1985-FMT-VI.6.17.2, 1985-SR-IV.2.1.4-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5180-initialize-replacing-two-categories-85:
      *> the REPLACING item names one category. N is numeric and gets
      *> zeros; X is alphanumeric and keeps its content: an item "is
      *> initialized only if it belongs to the category specified in
      *> the REPLACING phrase" (§1985:VI.6.17.4 GR2a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5180ICK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3) VALUE 123.
           05  X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           INITIALIZE G REPLACING NUMERIC DATA BY ZERO.
           DISPLAY G.
           STOP RUN.
