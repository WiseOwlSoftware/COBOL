      *>--- conformance-case
      *> id: 1985-GR-III_2-p7
      *> rules: [1985-GR-III.2-p7]
      *> accept: [85]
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
      *> §1985:III.2 p7 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p7: an alphanumeric function's value is a string
      * of one or more characters. Expect: F1 ABC 3 OK / F2 1 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S   PIC X(3).
       01  L   PIC 9.
       01  L-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION UPPER-CASE ("abc") TO S.
           COMPUTE L = FUNCTION LENGTH (FUNCTION UPPER-CASE ("abc")).
           IF S = "ABC" AND L = 3
               MOVE L TO L-E
               DISPLAY "F1 " S " " L-E " OK"
           ELSE
               MOVE L TO L-E
               DISPLAY "F1 " S " " L-E " BAD"
           END-IF.
           COMPUTE L = FUNCTION LENGTH (FUNCTION CHAR (67)).
           IF FUNCTION ORD (FUNCTION CHAR (67)) = 67 AND L = 1
               MOVE L TO L-E
               DISPLAY "F2 " L-E " OK"
           ELSE
               MOVE L TO L-E
               DISPLAY "F2 " L-E " BAD"
           END-IF.
           STOP RUN.
