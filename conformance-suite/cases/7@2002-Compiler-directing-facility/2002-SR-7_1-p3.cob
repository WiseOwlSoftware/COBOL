      *>--- conformance-case
      *> id: 2002-SR-7_1-p3
      *> rules: [2002-SR-7.1-p3, 2014-SR-7.2.3.2-1, 2002-SR-7.1.3.2-1]
      *> accept: [2002, 2014]
      *> files: [REPL.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1 p3 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZTEXT PIC X(5) VALUE "WRONG".
       PROCEDURE DIVISION.
           COPY REPL REPLACING ==ZZTEXT== BY =="HELLO"==.
           DISPLAY MSG-TOKEN
           DISPLAY ZZTEXT
           STOP RUN.
