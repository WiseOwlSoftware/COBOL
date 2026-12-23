      *>--- conformance-case
      *> id: 2002-SR-7_1-p3-2
      *> rules: [2002-SR-7.1-p3, 2014-SR-7.2-p4, 2014-SR-7.2-p3]
      *> accept: [2002, 2014]
      *> files: [P3LIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 p3 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:7.1 p3: the library line 'RPL ==QQ== BY ==DISPLAY==.' is a
      *> REPLACE statement only after COPY REPLACING turns RPL into REPLACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3COPY.
       PROCEDURE DIVISION.
           COPY P3LIB REPLACING ==RPL== BY ==REPLACE==.
           QQ "R-OK".
           STOP RUN.
