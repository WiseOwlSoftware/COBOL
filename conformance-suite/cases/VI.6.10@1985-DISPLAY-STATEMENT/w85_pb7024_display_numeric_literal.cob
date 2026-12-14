      *>--- conformance-case
      *> id: w85_pb7024_display_numeric_literal
      *> rules: [1985-SR-VI.6.10.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.10.3 SR2 - "If literal-1 is numeric, then it must be
      *> an unsigned integer." The legal form, DISPLAY 12, is accepted.
      *> It lies in paragraph P2, which nothing names and which follows
      *> a STOP RUN, so no run executes it: the form DISPLAY gives a
      *> numeric operand is the implementor's (§1985:VI.6.10.4 GR1), so
      *> the run shows only the alphanumeric literals A and B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85DNLIT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           DISPLAY "B".
           STOP RUN.
       P2.
           DISPLAY 12.
