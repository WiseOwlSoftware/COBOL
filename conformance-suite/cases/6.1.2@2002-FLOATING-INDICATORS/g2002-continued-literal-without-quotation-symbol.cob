      *>--- conformance-case
      *> id: g2002-continued-literal-without-quotation-symbol
      *> rules: [2002-SR-6.1.2.1-6, 1985-SR-IV.7.2.2-p2,
      *>    2002-GR-6.2.4-p5]
      *> flag: {kind: syntax, at: [85, 2002], why: "the marked line
      *>    begins with a character that is not the quotation symbol
      *>    its text says it shall begin with"}
      *> control: g2002-continued-literal-without-quotation-symbol-control
      *> source-format: fixed
      *>---
      *> The continuation line of an alphanumeric literal does not begin
      *> with the quotation symbol.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONTLIT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
<<0600-    0123".
000700     STOP RUN.
