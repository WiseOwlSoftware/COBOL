      *>--- conformance-case
      *> id: 2002-SR-8_1_1-p3-2
      *> rules: [2002-SR-8.1.1-p3, 2014-SR-8.1.1-p3, SR-8.1.2-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.1.1 p3 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 日本語の注釈: comments may contain any characters of the coded
      *> character set used for writing source code: é ß 日本 @#[]{}
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTSET.
       PROCEDURE DIVISION.
      * café ñ 日本 it's a "half-quoted comment
      / 日本 slash comment line: é " '
           DISPLAY "OK" *> inline comment: ß 日本 it's "quoted
           DISPLAY "OK2". *> もう一つ
           STOP RUN.
