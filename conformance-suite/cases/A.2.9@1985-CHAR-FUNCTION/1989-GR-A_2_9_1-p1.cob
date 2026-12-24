      *>--- conformance-case
      *> id: 1989-GR-A_2_9_1-p1
      *> rules: [1989-GR-A.2.9.1-p1, 2014-RV-15.14-p1]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1989:A.2.9.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1976).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination DOC-A.1-8 (the ordinal position of a native
      *> character is its code unit plus one, so CHAR(66) is A), not on
      *> the rule alone. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-20.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCHAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION CHAR(66) TO X.
           IF X = "A"
               DISPLAY "OK   CHAR(66) is A in the native sequence"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR(66) is A in the native sequence"
           END-IF.
           COMPUTE I = FUNCTION LENGTH(FUNCTION CHAR(66)).
           IF I = 1
               DISPLAY "OK   CHAR is one character"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is one character"
           END-IF.
           MOVE FUNCTION CHAR(66) TO X(2:1).
           IF X(1:2) = "AA"
               DISPLAY "OK   CHAR is an alphanumeric sending item"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is an alphanumeric sending item"
           END-IF.
           COMPUTE N = FUNCTION ORD(FUNCTION CHAR(66)).
           IF N = 66
               DISPLAY "OK   ORD of CHAR"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ORD of CHAR"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           STOP RUN.
