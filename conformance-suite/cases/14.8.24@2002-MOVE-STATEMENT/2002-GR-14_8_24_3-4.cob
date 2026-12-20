      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-4
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.3 GR4 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVEGR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(3) SIGN LEADING SEPARATE VALUE -123.
       01 X PIC X(5).
       01 U PIC 9(3).
       01 T PIC S9(3) SIGN LEADING SEPARATE.
       01 A PIC X(2) VALUE "12".
       01 N PIC 9(4).
       01  U-E PIC ZZ9.
       01  T-E PIC +999.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE S TO X
           DISPLAY "[" X "]"
           MOVE S TO U
           MOVE U TO U-E
           DISPLAY U-E
           MOVE U TO T
           MOVE T TO T-E
           DISPLAY T-E
           MOVE A TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
