      *>--- conformance-case
      *> id: pb1415_all_zero_numeric_85
      *> rules: [SR-8.3.3.6.3-1, 1985-SR-IV.4.2.2.2.3-p4,
      *>    1985-GR-IV.4.2.2.2.3-1]
      *> accept: [85]
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> ALL ZERO WHERE THE LITERAL IS NUMERIC-RESTRICTED, AT COBOL-85 (kb/Work PB1415).
      *> ISO/IEC 1989:2023 §2023:8.3.3.6.3 SR1a admits ZERO in a numeric-restricted
      *> position only "without the ALL phrase"; the edge is DERIVED at 2002 (VCR Table 7
      *> row 7.28), and at 85 the word ALL before a figurative word is redundant: CCVS-85
      *> writes VALUE ALL ZEROS on PIC 999 (NC201A). So each ALL ZERO below IS the
      *> figurative ZERO (§2023:8.3.3.6.4 GR4, the numeric value 0):
      *>   V6 PIC 9(3) VALUE ALL ZEROES      -> 0
      *>   V7 packed VALUE ALL ZEROS          -> V7 ZERO
      *>   88 C4 VALUE ALL ZERO over V4 = 0   -> C4 TRUE
      *>   ADD ALL ZERO TO N (N = 5)          -> 5
      *>   IF ALL ZEROS > V6 (0 > 0, V6 = 0)    -> NOT GT
      *>   COMPUTE N = ALL ZERO (N = 5)       -> 0 (kb/Work PB3830 R2-1:
      *>     the COMPUTE re-route reads its operand through the same gate)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1415AZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V6 PIC 9(3) VALUE ALL ZEROES.
       01 V7 PIC S9(3)V9 PACKED-DECIMAL VALUE ALL ZEROS.
       01 V4 PIC 9 VALUE 0.
          88 C4 VALUE ALL ZERO.
       01 N PIC 9(3) VALUE 5.
       01  V6-E PIC ZZ9.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE V6 TO V6-E
           DISPLAY V6-E
           IF V7 = ZERO
               DISPLAY "V7 ZERO"
           ELSE
               DISPLAY "V7 NONZERO"
           END-IF
           IF C4
               DISPLAY "C4 TRUE"
           ELSE
               DISPLAY "C4 FALSE"
           END-IF
           ADD ALL ZERO TO N
           MOVE N TO N-E
           DISPLAY N-E
           IF ALL ZEROS > V6
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT GT"
           END-IF
           COMPUTE N = ALL ZERO
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
