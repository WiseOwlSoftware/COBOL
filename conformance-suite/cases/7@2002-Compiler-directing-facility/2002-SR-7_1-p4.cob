      *>--- conformance-case
      *> id: 2002-SR-7_1-p4
      *> rules: [2002-SR-7.1-p4, 2014-SR-7.2-p4, SR-7.2.1-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.1 p4 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "Other indicators, language elements, and separators need not
      *> be syntactically correct until the completion of the text
      *> manipulation stage": SHOW ( has a left parenthesis without its
      *> right one until the REPLACE statement takes it away, and the
      *> omitted line has right parentheses without a left one. A
      *> compiler that wants balanced pairs in the initial text refuses
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLTEST.
       PROCEDURE DIVISION.
           REPLACE ==SHOW-IT== BY ==DISPLAY==
                   ==SHOW (== BY ==DISPLAY==.
       MAIN-PARA.
           SHOW-IT "BEFORE-REPLACE-INVALID".
           SHOW-IT "OK".
           SHOW ( "PARENTHESIS".
       >>IF 1 = 2
           TOTAL ( NONSENSE , ; ) ) HERE.
       >>END-IF
           STOP RUN.
