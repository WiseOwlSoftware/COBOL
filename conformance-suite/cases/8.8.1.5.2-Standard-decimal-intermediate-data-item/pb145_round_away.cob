      *>--- conformance-case
      *> id: pb145_round_away
      *> rules: [GR-8.8.1.5.2-1, GR-8.8.1.5.2-3, SR-8.10-T2.13,
      *>    SR-8.10-T2.26, 2014-GR-8.8.1.5.1-1, 2014-GR-11.9.9.2-4,
      *>    2014-GR-8.8.1.5.1-p1, 2014-SR-8.10-T1.44,
      *>    2014-GR-8.8.1.5.1-p3, 2014-FMT-11.9.9.1,
      *>    2014-GR-8.8.1.5.1-3, DOC-A.3-10, 2014-DOC-A.3-5,
      *>    GR-8.8.1.5.2-p1, 2014-SR-8.10-T1.32]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-10]
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145RA.
      *> kb/Work PB145 - 8.8.1.5.2 r1/r3 + 11.9.11.2 rule 3: the
      *> INTERMEDIATE ROUNDING mode decides (a) the 35-digit exact-tie
      *> reduction (r3b away vs r3c to-even, both kept-digit parities),
      *> (b) the 36-digit literal's r1 conversion (and NUMVAL-F, the
      *> second inexact producer), (c) the gradual-underflow landing on
      *> the 10**-6176 quantum. Values derived per leg in the header of
      *> each expectation.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 M PIC 999.
       01 Q PIC 9.
       01  R-E PIC X.
       01  M-E PIC ZZ9.
       01  Q-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
           MOVE R TO R-E
           DISPLAY "TIE=" R-E
           COMPUTE R = 2.000000000000000000000000000000003E+33 / 2
               - 1.0E+33
           MOVE R TO R-E
           DISPLAY "TIE2=" R-E
           COMPUTE M = 1.23456789012345678901234567890123455E0
               * 1.0E+33 - 1.234567890123456789012345678901E+33
           MOVE M TO M-E
           DISPLAY "L36=" M-E
           COMPUTE Q = (1.5E-6000 / 1.0E+176) * 1.0E+6144 * 1.0E+32
           MOVE Q TO Q-E
           DISPLAY "SUB=" Q-E
           STOP RUN.
