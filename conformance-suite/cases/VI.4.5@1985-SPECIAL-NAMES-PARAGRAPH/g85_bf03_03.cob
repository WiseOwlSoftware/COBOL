      *>--- conformance-case
      *> id: g85_bf03_03
      *> rules: [1985-GR-VI.4.5.4-7, 2014-GR-8.3.1.2.5.3-6,
      *>    2014-GR-8.3.1.2.5.3-5]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:VI.4.5.4 GR7 - HIGH-VALUE and LOW-VALUE written as
      *> literals in the SPECIAL-NAMES paragraph are the characters with
      *> the highest and lowest positions in the NATIVE collating
      *> sequence. AL lists "B" HIGH-VALUE "A" LOW-VALUE, so native
      *> ordinal 65536 (NHI, §1985:VI.4.5.4 GR8) takes position 2 and
      *> native ordinal 1 (NLO) position 4 of the program collating
      *> sequence; ORD and the comparisons fail if either figurative
      *> constant resolved to any other character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0303.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" HIGH-VALUE "A" LOW-VALUE
           SYMBOLIC CHARACTERS NHI NLO ARE 65536 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XH PIC X.
       01  XL PIC X.
       01  XA PIC X VALUE "A".
       01  N5 PIC 9(5).
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE NHI TO XH.
           MOVE NLO TO XL.
           COMPUTE N5 = FUNCTION ORD(XH).
           MOVE N5 TO N5-E
           DISPLAY "ORD-NHI=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XL).
           MOVE N5 TO N5-E
           DISPLAY "ORD-NLO=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XA).
           MOVE N5 TO N5-E
           DISPLAY "ORD-A=" N5-E.
           IF XH < XA
               DISPLAY "NHI-LT-A"
           ELSE
               DISPLAY "NHI-NOT-LT-A".
           IF XL > XA
               DISPLAY "NLO-GT-A"
           ELSE
               DISPLAY "NLO-NOT-GT-A".
           DISPLAY "LV=" LOW-VALUE.
           STOP RUN.
