      *>--- conformance-case
      *> id: copy-replacing-that-joins-a-copy-statement-85
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [R85JOINC.cpy, PB5126IN.cpy]
      *> flag: {kind: syntax, at: [85], why: "the text of the COPY
      *>    statement and the library text decide it"}
      *> control: copy-replacing-that-joins-a-copy-statement-85-control
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement."
      *> The library text is CO(4)PY PB5126IN. and holds no word COPY. The
      *> words (4) are replaced by nothing, and by GR10 "additional spaces
      *> may be introduced only between text words where there already
      *> exists a space", so the text produced is a COPY statement of a
      *> text that exists. In the control the same replacement makes a
      *> DISPLAY statement. A compiler that looks for a COPY statement in
      *> the library text before the replacement accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21CJF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
<<         COPY R85JOINC REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
