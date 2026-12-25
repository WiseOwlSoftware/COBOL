      *>--- conformance-case
      *> id: replace-that-joins-a-copy-statement-85
      *> rules: [1985-GR-XII.3.4-5]
      *> files: [RPLCPYT.cpy]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the REPLACE
      *>    statement and the text it replaces decide it"}
      *> control: replace-that-joins-a-copy-statement-85-control
      *>---
      *> §1985:XII.3.4 GR5: "The text produced as a result of the
      *> processing of a REPLACE statement must contain neither a COPY
      *> statement nor a REPLACE statement."
      *> The words (4) are replaced by nothing, so CO and PY become one
      *> word and the marked line a COPY statement of a text that
      *> exists. The source text itself holds no word COPY. In the
      *> control the same replacement makes the word DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPY.
       PROCEDURE DIVISION.
           REPLACE ==(4)== BY ====.
       P-1.
           DISPLAY "START".
<<         CO(4)PY RPLCPYT.
           DISPLAY "END".
           STOP RUN.
