      *>--- conformance-case
      *> id: w85_pb7024_pin_enter_refused
      *> rules: [1985-GR-VI.6.12.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The row is implementor-only: "The
      *> ENTER statement provides a means of allowing the use of more
      *> than one language in the same program" (§1985:VI.6.12.1 p1),
      *> and "An implementation of Standard COBOL may include the ENTER
      *> statement or not, at the option of the implementor"
      *> (§1985:I.1.5.2.5.5). A refusal: WiseOwl does not provide ENTER
      *> and compiles no other language in-line, so the ENTER sentences
      *> below, the one naming another language and the return
      *> sentence ENTER COBOL, are refused at 85 with COBOL7240 (kb/Work
      *> PB5308). A compiler that accepts them fails this test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PENT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE".
           ENTER OTHERLANG.
           ENTER COBOL.
           DISPLAY "AFTER".
           STOP RUN.
