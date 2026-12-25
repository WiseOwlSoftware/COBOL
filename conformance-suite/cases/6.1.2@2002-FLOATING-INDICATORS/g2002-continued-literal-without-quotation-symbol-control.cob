      *>--- conformance-case
      *> id: g2002-continued-literal-without-quotation-symbol-control
      *> rules: [2002-SR-6.1.2.1-6, 1985-SR-IV.7.2.2-p2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of g2002-continued-literal-without-quotation-symbol:
      *> the same program without the violation.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONTLITK.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
000600-    "0123".
000700     STOP RUN.
