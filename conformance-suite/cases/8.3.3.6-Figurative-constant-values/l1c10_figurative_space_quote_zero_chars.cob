      *>--- conformance-case
      *> id: l1c10_figurative_space_quote_zero_chars
      *> rules: [GR-8.3.3.6.4-5, GR-8.3.3.6.4-8, DOC-A.1-74,
      *>    1985-GR-IV.4.2.2.2.3-2, 1985-GR-IV.4.2.2.2.3-5, GR-8.3.3.6.4-1,
      *>    2014-DOC-A.1-67, 2014-GR-8.3.1.2.5.3-7,
      *>    2014-SR-8.3.1.2.5.2-1]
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
      *> ISO §2023:8.3.3.6.4 GR5/GR8/GR1 — SPACE QUOTE ZERO char values
      *>
      *> Rows pinned: GR-8.3.3.6.4-5, GR-8.3.3.6.4-8 (first
      *> sentence), DOC-A.1-74 (alphanumeric half, --std 85).
      *>  GR5 "The space format represents one or more of the
      *>    character space in the computer's runtime coded
      *>    character set."
      *>  GR8 "The quote format represents one or more of the
      *>    quotation mark character ' " ' in the computer's
      *>    runtime coded character set."
      *>  GR1 "the character value representation of the figurative
      *>    constant ZERO (ZEROS, ZEROES), SPACE (SPACES), and QUOTE
      *>    (QUOTES) is the value of the character '0', space, and
      *>    '"', respectively ... The implementor shall specify the
      *>    unique representation". docs/CONFORMANCE.md DOC-A.1-74:
      *>    SPACE U+0020, ZERO U+0030, QUOTE U+0022; with no PROGRAM
      *>    COLLATING SEQUENCE, FUNCTION ORD gives 33 / 49 / 35.
      *> cite.py --check:
      *>  OK  §2023:8.3.3.6.4 GR5  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR8  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR1  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR2  (General rules)   fill fixed-length item
      *>  OK  §2023:8.3.3.6.4 GR3  (General rules)   b) one char in DISPLAY
      *>  OK  §2023:8.3.3.5.3 SR3  (Syntax rules)    "" in a literal is one "
      *>  OK  §2023:15.70.4 RV1  (Returned value rules)  ORD position
      *>
      *> Derivation of each expected line:
      *>  SP=[   ]   MOVE SPACE to X(3): GR2 repeats the one-char
      *>             string to 3 positions; GR5 makes it space.
      *>  SP1=[ ]    DISPLAY SPACE: GR3 b) one char; GR5 space.
      *>  SPEQ=Y     X3 = "   " (literal of three spaces).
      *>  QT=["""]   MOVE QUOTE to X(3): GR2 + GR8, three '"'.
      *>  QT1=["]    DISPLAY QUOTE: GR3 b) one '"'.
      *>  QTEQ=Y     X3 = """""""": 8.3.3.5.3 SR3 makes each "" one
      *>             '"', so the literal content is three '"'.
      *>  ZR=[000]   MOVE ZERO to X(3): GR1/GR4 the character '0'.
      *>  ZREQ=Y     X3 = "000".
      *>  ORD= 33  33  49  35   ORD of X(1) holding the literal " ",
      *>             then SPACE, ZERO, QUOTE: the DOC-A.1-74 values
      *>             33/49/35; the first two equal proves SPACE is the
      *>             same character as the literal space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3).
       01 X1 PIC X.
       01 O1 PIC 999.
       01 O2 PIC 999.
       01 O3 PIC 999.
       01 O4 PIC 999.
       01  O1-E PIC ZZ9.
       01  O2-E PIC ZZ9.
       01  O3-E PIC ZZ9.
       01  O4-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACE TO X3.
           DISPLAY "SP=[" X3 "]".
           DISPLAY "SP1=[" SPACE "]".
           IF X3 = "   " DISPLAY "SPEQ=Y" ELSE DISPLAY "SPEQ=N".
           MOVE QUOTE TO X3.
           DISPLAY "QT=[" X3 "]".
           DISPLAY "QT1=[" QUOTE "]".
           IF X3 = """""""" DISPLAY "QTEQ=Y" ELSE DISPLAY "QTEQ=N".
           MOVE ZERO TO X3.
           DISPLAY "ZR=[" X3 "]".
           IF X3 = "000" DISPLAY "ZREQ=Y" ELSE DISPLAY "ZREQ=N".
           MOVE " " TO X1.
           COMPUTE O1 = FUNCTION ORD (X1).
           MOVE SPACE TO X1.
           COMPUTE O2 = FUNCTION ORD (X1).
           MOVE ZERO TO X1.
           COMPUTE O3 = FUNCTION ORD (X1).
           MOVE QUOTE TO X1.
           COMPUTE O4 = FUNCTION ORD (X1).
           MOVE O1 TO O1-E
           MOVE O2 TO O2-E
           MOVE O3 TO O3-E
           MOVE O4 TO O4-E
           DISPLAY "ORD=" O1-E " " O2-E " " O3-E " " O4-E.
           STOP RUN.
