      *>--- conformance-case
      *> id: 1985-GR-III_2-p6
      *> rules: [1985-GR-III.2-p6]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR/ORD) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:III.2 p6 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p6: an alphanumeric character is any character
      * of the computer's character set: each of the 256 ordinal
      * positions round-trips through a PIC X item.
      * Expect: CHARS 256 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6AN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C   PIC X.
       01  I   PIC 999.
       01  N   PIC 999 VALUE 0.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P0.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 256
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION ORD (C) = I
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           IF N = 256
               MOVE N TO N-E
               DISPLAY "CHARS " N-E " OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "CHARS " N-E " BAD"
           END-IF.
           STOP RUN.
