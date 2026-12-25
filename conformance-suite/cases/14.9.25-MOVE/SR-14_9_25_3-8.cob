      *>--- conformance-case
      *> id: SR-14_9_25_3-8
      *> rules: [SR-14.9.25.3-8, 2014-SR-14.9.24.2-8]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR8 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> W-BIN is of USAGE BINARY, none of the four usages the rule
      *> names, so the table of moves decides: an integer may be moved
      *> to an alphanumeric item (123). Fails if the rule is applied to
      *> every binary usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-LONG  USAGE BINARY-LONG  VALUE 1234.
       01 B-SHORT USAGE BINARY-SHORT VALUE -56.
       01 B-CHAR  USAGE BINARY-CHAR  VALUE 7.
       01 N6      PIC 9(6).
       01 E-NUM   PIC ZZZ,ZZ9.
       01 E-NEG   PIC -(5)9.
       01 N2      PIC 99.
       01  N6-E PIC ZZZZZ9.
       01  N2-E PIC Z9.
       01  W-BIN PIC 9(3) USAGE BINARY VALUE 123.
       01  W-BX PIC X(3).
       PROCEDURE DIVISION.
           MOVE B-LONG TO N6
           MOVE B-LONG TO E-NUM
           MOVE B-SHORT TO E-NEG
           MOVE B-CHAR TO N2
           MOVE N6 TO N6-E
           DISPLAY N6-E
           DISPLAY E-NUM
           DISPLAY E-NEG
           MOVE N2 TO N2-E
           DISPLAY N2-E
           MOVE W-BIN TO W-BX
           DISPLAY "[" W-BX "]"
           STOP RUN.
