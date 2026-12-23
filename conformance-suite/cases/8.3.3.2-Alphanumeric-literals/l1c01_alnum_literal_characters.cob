      *>--- conformance-case
      *> id: l1c01_alnum_literal_characters
      *> rules: [SR-8.3.3.2.3-2, SR-8.3.3.2.3-4, 2014-DOC-A.1-36,
      *>    2014-SR-8.3.1.2.1.2-2, 2014-SR-8.3.1.2.1.2-4,
      *>    2014-GR-8.3.1.2.1.3-3, 2014-GR-8.5.1.3-p1]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.2.3 SR2 and r4 — format 1 literal content: any
      *> source character; the doubled delimiter is the opener's own
      *> THE RULES:
      *>   cite.py --check 8.3.3.2.3 "Character-1 may be any character
      *>     in the coded character set that the implementor has chosen
      *>     for source code representation" -> OK §2023:8.3.3.2.3 SR2
      *>   cite.py --check 8.3.3.2.3 "The two contiguous quotation
      *>     symbols used to represent a single quotation symbol
      *>     character shall be in the same coded character set
      *>     representation as the opening quotation symbol"
      *>     -> OK §2023:8.3.3.2.3 SR4
      *>   cite.py --check 8.3.3.2.3 "Two contiguous quotation symbol
      *>     characters matching the quotation symbol used in the
      *>     opening delimiter represent a single occurrence"
      *>     -> OK §2023:8.3.3.2.3 SR3
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence" -> OK §2023:15.70.1
      *> The source and compile-time alphanumeric set is UTF-16, one
      *> character per code unit; a native ordinal is the code unit + 1
      *> (docs/CONFORMANCE.md DOC-A.1-8). This file is UTF-8 source.
      *> DERIVATION of every .out line (r2):
      *>   "é中x" is three characters (U+00E9, U+4E2D, x) -> LEN-1=3
      *>   ORD(char 1) = 0xE9 + 1 = 234          -> ORD-E=  234
      *>   ORD(char 2) = 0x4E2D + 1 = 20014      -> ORD-CJK=20014
      *>   MOVE to X(3) and DISPLAY round-trips them       -> [é中x]
      *> (r3/r4): only the opener's own symbol, in its own
      *> representation, doubles. U+FF02 FULLWIDTH QUOTATION MARK is
      *> not that representation, so "A＂＂B" holds FOUR ordinary
      *> characters; an apostrophe pair inside a quote-delimited
      *> literal is not the opener's symbol either.
      *>   "A＂＂B": 4 chars                                -> LEN-FW=4
      *>     ORD(char 2) = 0xFF02 + 1 = 65283    -> ORD-FW=65283
      *>   "A""B": 3 chars, char 2 = '"'                   -> LEN-DQ=3
      *>     ORD(char 2) = 0x22 + 1 = 35         -> ORD-DQ=   35
      *>   "A''B": 4 chars                                 -> LEN-AP=4
      *> The apostrophe-delimited twin 'A''B' (3 chars) is a COBOL-2002
      *> literal (§2002:F.2 item 3) and is a leg of the 2002 golden
      *> 8.3.5-Separators/pb5160_apostrophe_quotation_symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(5).
       01 L  PIC 9.
       01 X3 PIC X(3).
       01 X4 PIC X(4).
       01  L-E PIC X.
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE L = FUNCTION LENGTH("é中x")
           MOVE L TO L-E
           DISPLAY "LEN-1=" L-E
           MOVE "é中x" TO X3
           COMPUTE R = FUNCTION ORD(X3(1:1))
           MOVE R TO R-E
           DISPLAY "ORD-E=" R-E
           COMPUTE R = FUNCTION ORD(X3(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-CJK=" R-E
           DISPLAY "[" X3 "]"
           COMPUTE L = FUNCTION LENGTH("A＂＂B")
           MOVE L TO L-E
           DISPLAY "LEN-FW=" L-E
           MOVE "A＂＂B" TO X4
           COMPUTE R = FUNCTION ORD(X4(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-FW=" R-E
           COMPUTE L = FUNCTION LENGTH("A""B")
           MOVE L TO L-E
           DISPLAY "LEN-DQ=" L-E
           MOVE "A""B" TO X3
           COMPUTE R = FUNCTION ORD(X3(2:1))
           MOVE R TO R-E
           DISPLAY "ORD-DQ=" R-E
           COMPUTE L = FUNCTION LENGTH("A''B")
           MOVE L TO L-E
           DISPLAY "LEN-AP=" L-E
           STOP RUN.
