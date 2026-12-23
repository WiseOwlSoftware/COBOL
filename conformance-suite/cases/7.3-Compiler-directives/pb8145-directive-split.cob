      *>--- conformance-case
      *> id: pb8145-directive-split
      *> rules: [SR-7.3.3-1, 2002-SR-7.2.2-1, 2014-SR-7.3.2-1]
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR1 (§2002:7.2.2; §2014:7.3.2): "A compiler
      *> directive shall be specified on one line". The compiler
      *> directive indicator is on one line and its directive word on
      *> the continuation line, so the join, not the author, writes the
      *> directive. The indicator itself is on one line: only this rule
      *> refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145D.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>
      -    IF 1 = 1
           DISPLAY "D"
       >>END-IF
           STOP RUN.
