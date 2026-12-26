      *>--- conformance-case
      *> id: copy-replacing-joins-a-copy-statement-85
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [CPYJN85.cpy, CPYJT85.cpy]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the COPY
      *>    statement and the library text decide it"}
      *> control: copy-replacing-joins-a-copy-statement-85-control
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement."
      *> In the library text the words (4) are replaced by nothing, so
      *> CO and PY become one word and the marked line a COPY statement
      *> of a text that exists. The library text itself holds no word
      *> COPY. In the control the same replacement makes the word
      *> DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPJOIN85.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY CPYJN85 REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
