      *>--- conformance-case
      *> id: pb6730_sum_clause_native_refused_85
      *> rules: [GR-11.9.5.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6730 - REFUSED BELOW 2002: the OPTIONS paragraph and its ARITHMETIC clause are 2002 syntax, so the
      *> program of the accepted test of the same name is refused at COBOL-85 (no ARITHMETIC clause). The accepted
      *> test is pb6730_sum_clause_native_under_standard; the report SUM clause is an operation of native
      *> arithmetic under ARITHMETIC IS STANDARD when an addend has a
      *> native usage (here FLOAT-LONG).
      *> "Standard arithmetic is a standard method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions"
      *>   cite.py: OK  §2002:8.8.1.3  (Standard arithmetic)
      *> and, in the same clause, a data item "described with a usage of
      *> binary-char, binary-short, binary-long, binary-double,
      *> float-short, float-long, or float-extended" that is an operand
      *> in the SUM clause is evaluated by native arithmetic
      *>   cite.py: OK  §2014:8.8.1.3  (Standard arithmetic)
      *>
      *> DERIVATION. FL is FLOAT-LONG 0.1 (IEEE binary64
      *> 0.1000000000000000055511151231257827). Three native additions
      *> give the binary64 sum 0.3000000000000000444089209850062616, the
      *> value printed 0.30000000000000004, stored in the counter's 17
      *> decimals as 030000000000000004 (digits, point implied).
      *> Standard decimal arithmetic would give the exact 0.3
      *> (030000000000000000), which is the defect: the SUM clause
      *> ignored the native operand.
      *> S1  SUM FL: the driven arm (an addition at each GENERATE).
      *> S2  SUM SRC: the rolled arm (SRC's SOURCE is the FLOAT-LONG
      *>     item, added when the detail group is processed).
      *> Each counter is displayed before TERMINATE, so the value is the
      *> counter's content (§2023:13.18.54.4 GR5 and GR12), and compared
      *> with ACC, the same three additions by the ADD statement, which
      *> §2002:8.8.1.3 also makes native for a FLOAT-LONG operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6730R.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6730r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FL   USAGE FLOAT-LONG VALUE 0.1.
       01  ACC  PIC 9V9(17) VALUE 0.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  SRC COLUMN 1 PIC 9V9(17) SOURCE FL.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 9V9(17) SUM FL.
           05  S2 COLUMN 22 PIC 9V9(17) SUM SRC.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM 3 TIMES
              GENERATE DET
              ADD FL TO ACC
           END-PERFORM
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           DISPLAY "ACC=" ACC
           IF S1 = ACC
              DISPLAY "S1 EQUALS ACC"
           ELSE
              DISPLAY "S1 DIFFERS"
           END-IF
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
