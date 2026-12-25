      *>--- conformance-case
      *> id: copy-replacing-joins-a-copy-statement
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15]
      *> files: [CPYJOIN.cpy, CPYJTXT.cpy]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "the text of the
      *>    COPY statement and the library text decide it"}
      *> control: copy-replacing-joins-a-copy-statement-control
      *>---
      *> §2023:7.2.3.4 GR13 (§2014:7.2.2.3 GR14, §2002:7.1.2.3 GR15):
      *> "The replacing action of a COPY statement shall not introduce a
      *> COPY statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line."
      *> In the library text the words (4) are replaced by nothing, so
      *> CO and PY become one word and the marked line a COPY statement
      *> of a text that exists. The library text itself holds no word
      *> COPY. In the control the same replacement makes the word
      *> DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPJOIN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY CPYJOIN REPLACING ==(4)== BY ====.
           DISPLAY "END".
           STOP RUN.
