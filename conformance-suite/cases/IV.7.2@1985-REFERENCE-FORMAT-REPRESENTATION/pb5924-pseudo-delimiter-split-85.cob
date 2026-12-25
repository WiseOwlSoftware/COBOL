      *>--- conformance-case
      *> id: pb5924-pseudo-delimiter-split-85
      *> rules: [1985-SR-IV.7.2.2-p4, 1985-SR-III.2-p230]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-pseudo-delimiter-split-85-control
      *>---
      *> §1985:IV.7.2.2 p4: "Both characters composing the separator
      *> '==' must be on the same line." The first of the two ends the
      *> continued line, and the second begins the continuation line,
      *> which is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQEQS.
       PROCEDURE DIVISION.
       P1.
           REPLACE =
<<    -    =AAA== BY =="OK"==.
           DISPLAY AAA.
           STOP RUN.
