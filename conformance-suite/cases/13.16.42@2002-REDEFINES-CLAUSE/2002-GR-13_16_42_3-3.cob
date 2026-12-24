      *>--- conformance-case
      *> id: 2002-GR-13_16_42_3-3
      *> rules: [2002-GR-13.16.42.3-3, 2014-GR-13.18.44.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.3 GR3 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: each
      *> definition is used by the VALIDATE statement independently of
      *> the others, subjecting the same data locations to more than one
      *> set of checks; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALREDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  F-A                PIC X(3) DESTINATION D-A.
           05  F-N REDEFINES F-A  PIC 9(3) DESTINATION D-N.
       01  D-A                    PIC X(3) VALUE "---".
       01  D-N                    PIC 9(3) VALUE ZERO.
       01  E-N                    PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "123" TO IN-REC
           VALIDATE IN-REC
           MOVE D-N TO E-N
           DISPLAY "A=" D-A
           DISPLAY "N=" E-N
           STOP RUN.
