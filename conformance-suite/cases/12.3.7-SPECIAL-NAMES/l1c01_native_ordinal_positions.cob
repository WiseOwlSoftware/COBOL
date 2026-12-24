      *>--- conformance-case
      *> id: l1c01_native_ordinal_positions
      *> rules: [GR-12.3.7.4-6, DOC-A.1-8, 1985-GR-III.2-p179,
      *>    2014-DOC-A.1-8, 2014-RV-15.14.3-1]
      *> accept: [85, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD/CHAR) and fixes none: without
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
      *> ISO §2023:12.3.7.4 GR6 (SPECIAL-NAMES) — native ordinal positions
      *> THE RULE (A.1 item 8; documented choice: docs/CONFORMANCE.md
      *> row DOC-A.1-8, "ordinal = UTF-16 code unit + 1"):
      *>   cite.py --check 12.3.7.4 "The implementor shall define the
      *>     order of characters within the native alphanumeric coded
      *>     character set and the native national coded character set,
      *>     associating each character with an ordinal position"
      *>     -> OK §2023:12.3.7.4 GR6
      *>   cite.py --check 12.3.6.4 "When the PROGRAM COLLATING SEQUENCE
      *>     clause is not specified and the source unit is not
      *>     contained within a source unit for which a PROGRAM
      *>     COLLATING SEQUENCE clause is specified, the initial program
      *>     collating sequences are the native alphanumeric collating
      *>     sequence" -> OK §2023:12.3.6.4 GR10
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence. The lowest ordinal position is
      *>     1." -> OK §2023:15.70.1
      *>   cite.py --check 15.15.4 "The returned value shall be the
      *>     character in the alphanumeric program collating sequence
      *>     having the ordinal position specified by argument-1"
      *>     -> OK §2023:15.15.4 RV1
      *> No PROGRAM COLLATING SEQUENCE is written, so ORD and CHAR see
      *> the native order directly (§2023:12.3.6.4 10).
      *> DERIVATION of every .out line:
      *>   ORD(" ")  U+0020 = 32  -> 32 + 1   -> ORD-SPACE=   33
      *>   ORD("0")  U+0030 = 48              -> ORD-ZERO=   49
      *>   ORD("A")  U+0041 = 65              -> ORD-A=   66
      *>   ORD("a")  U+0061 = 97              -> ORD-LC-A=   98
      *>   ORD("~")  U+007E = 126             -> ORD-TILDE=  127
      *>   CHAR(66)  ordinal 66 = U+0041      -> C-66=[A]
      *>   CHAR(49)  ordinal 49 = U+0030      -> C-49=[0]
      *>   ORD(CHAR(98)) round trip           -> ROUND-98=   98
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(5).
       01 C  PIC X.
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD(" ")
           MOVE R TO R-E
           DISPLAY "ORD-SPACE=" R-E
           COMPUTE R = FUNCTION ORD("0")
           MOVE R TO R-E
           DISPLAY "ORD-ZERO=" R-E
           COMPUTE R = FUNCTION ORD("A")
           MOVE R TO R-E
           DISPLAY "ORD-A=" R-E
           COMPUTE R = FUNCTION ORD("a")
           MOVE R TO R-E
           DISPLAY "ORD-LC-A=" R-E
           COMPUTE R = FUNCTION ORD("~")
           MOVE R TO R-E
           DISPLAY "ORD-TILDE=" R-E
           MOVE FUNCTION CHAR(66) TO C
           DISPLAY "C-66=[" C "]"
           MOVE FUNCTION CHAR(49) TO C
           DISPLAY "C-49=[" C "]"
           COMPUTE R = FUNCTION ORD(FUNCTION CHAR(98))
           MOVE R TO R-E
           DISPLAY "ROUND-98=" R-E
           STOP RUN.
