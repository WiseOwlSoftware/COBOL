      *>--- conformance-case
      *> id: GR-7_2_4_4-7
      *> rules: [GR-7.2.4.4-7, 2014-GR-7.2.3.3-7, GR-7.2.4.4-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR7 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if ALSO cancels the active statement (rule a: A1 after
      *> LAST OFF would be A0), its operands do not come first (A1 for
      *> A2), the statement without ALSO leaves the queue (rule b: the
      *> eighth line would be A1), or LAST OFF does not take the
      *> statement from the queue (rule c).
      *> The last three lines are rule d: OFF without LAST cancels the
      *> active statement and the one in the queue, so TOK-A is the
      *> item again, also after a further LAST OFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TOK-A PIC XX VALUE "A0".
       PROCEDURE DIVISION.
           REPLACE ==TOK-A== BY =="A1"==.
           DISPLAY TOK-A.
           REPLACE ALSO ==TOK-A== BY =="A2"==
                        ==TOK-B== BY =="B1"==.
           DISPLAY TOK-A.
           DISPLAY TOK-B.
           REPLACE LAST OFF.
           DISPLAY TOK-A.
           REPLACE ALSO ==TOK-B== BY =="B2"==.
           DISPLAY TOK-B.
           REPLACE ==TOK-C== BY =="C1"==.
           DISPLAY TOK-C.
           DISPLAY TOK-A.
           REPLACE LAST OFF.
           DISPLAY TOK-A.
           REPLACE ==TOK-A== BY =="D1"==.
           REPLACE ALSO ==TOK-D== BY =="D2"==.
           DISPLAY TOK-A TOK-D.
           REPLACE OFF.
           DISPLAY TOK-A.
           REPLACE LAST OFF.
           DISPLAY TOK-A.
           STOP RUN.
