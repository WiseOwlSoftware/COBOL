      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1606-float-item-standard-decimal-below-2014
      *> rules: [GR-8.8.1.5.2-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.8.1.5.1 / §2023:8.8.1.5.2 GR1: the conversion of a floating-point
      *> data item into a standard-decimal intermediate data item exists only
      *> when standard-decimal arithmetic is in effect, and STANDARD-DECIMAL is
      *> a COBOL-2014 keyword of the ARITHMETIC clause: below 2014 the clause is
      *> refused with 0900 (and at 85 the OPTIONS paragraph's 0804 fires beside
      *> it). The positive companion is 8.8.1.5.2-Standard-decimal-intermediate-
      *> data-item/pb1606_float_item_conversion (kb/Work PB1606).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1606.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 0.1.
       01 D1 PIC V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D1 = F1
           DISPLAY D1
           STOP RUN.
      *>--- test
      *> id: pb145_round_away
      *> rules: [GR-8.8.1.5.2-1, GR-8.8.1.5.2-3]
      *> accept: [2023]
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
           DISPLAY "TIE=" R
           COMPUTE R = 2.000000000000000000000000000000003E+33 / 2
               - 1.0E+33
           DISPLAY "TIE2=" R
           COMPUTE M = 1.23456789012345678901234567890123455E0
               * 1.0E+33 - 1.234567890123456789012345678901E+33
           DISPLAY "L36=" M
           COMPUTE Q = (1.5E-6000 / 1.0E+176) * 1.0E+6144 * 1.0E+32
           DISPLAY "SUB=" Q
           GOBACK.
       END PROGRAM PB145RA.
      *>--- test
      *> id: pb145_round_trunc
      *> rules: [GR-8.8.1.5.2-1, GR-8.8.1.5.2-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145RT.
      *> kb/Work PB145 - 8.8.1.5.2 r1/r3 + 11.9.11.2 rule 3: the
      *> INTERMEDIATE ROUNDING mode decides (a) the 35-digit exact-tie
      *> reduction (r3b away vs r3c to-even, both kept-digit parities),
      *> (b) the 36-digit literal's r1 conversion (and NUMVAL-F, the
      *> second inexact producer), (c) the gradual-underflow landing on
      *> the 10**-6176 quantum. Values derived per leg in the header of
      *> each expectation.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 M PIC 999.
       01 Q PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
           DISPLAY "TIE=" R
           COMPUTE R = 2.000000000000000000000000000000003E+33 / 2
               - 1.0E+33
           DISPLAY "TIE2=" R
           COMPUTE M = 1.23456789012345678901234567890123455E0
               * 1.0E+33 - 1.234567890123456789012345678901E+33
           DISPLAY "L36=" M
           COMPUTE Q = (1.5E-6000 / 1.0E+176) * 1.0E+6144 * 1.0E+32
           DISPLAY "SUB=" Q
           GOBACK.
       END PROGRAM PB145RT.
      *>--- test
      *> id: pb145_round_even
      *> rules: [GR-8.8.1.5.2-1, GR-8.8.1.5.2-3, FMT-11.9.11.1]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145RE.
      *> kb/Work PB145 - 8.8.1.5.2 r1/r3 + 11.9.11.2 rule 3: the
      *> INTERMEDIATE ROUNDING mode decides (a) the 35-digit exact-tie
      *> reduction (r3b away vs r3c to-even, both kept-digit parities),
      *> (b) the 36-digit literal's r1 conversion (and NUMVAL-F, the
      *> second inexact producer), (c) the gradual-underflow landing on
      *> the 10**-6176 quantum. Values derived per leg in the header of
      *> each expectation.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 M PIC 999.
       01 Q PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
           DISPLAY "TIE=" R
           COMPUTE R = 2.000000000000000000000000000000003E+33 / 2
               - 1.0E+33
           DISPLAY "TIE2=" R
           COMPUTE M = 1.23456789012345678901234567890123455E0
               * 1.0E+33 - 1.234567890123456789012345678901E+33
           DISPLAY "L36=" M
           COMPUTE Q = (1.5E-6000 / 1.0E+176) * 1.0E+6144 * 1.0E+32
           DISPLAY "SUB=" Q
           GOBACK.
       END PROGRAM PB145RE.
