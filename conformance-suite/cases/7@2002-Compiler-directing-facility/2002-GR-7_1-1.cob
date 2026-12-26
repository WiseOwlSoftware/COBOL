      *>--- conformance-case
      *> id: 2002-GR-7_1-1
      *> rules: [2002-GR-7.1-1, 2002-GR-6-1, 2002-GR-7.1.2.3-8,
      *>    2014-GR-7.2-p6]
      *> accept: [2002, 2014]
      *> files: [CPYTXT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1 GR1 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "COPY statements and their incorporated text shall be
      *> identifiable in the expanded compilation group for purposes of
      *> any logically subsequent processing associated with a REPLACING
      *> phrase": the phrase acts on the library text (REPLACED) and not
      *> on the same words of the source text behind it (COPIED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTEST.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
           COPY CPYTXT.
           DISPLAY "AFTER".
           COPY CPYTXT REPLACING =="COPIED"== BY =="REPLACED"==.
           DISPLAY "COPIED".
           STOP RUN.
