*>--- conformance-case
*> id: pb65_selection_alignment
*> rules: [RV-15.59.4-1, RV-15.63.4-1, RV-15.63.4-2, RV-15.71.4-2,
*>    RV-15.72.4-2, RV-15.72.4-3, RV-15.6-T21.53, RV-15.6-T21.57]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> ISO §2023:8.8.4.2.4 / §2023:15.59 / §2023:15.63 / §2023:15.71 / §2023:15.72 — comparison and selection at 39 ALIGNED
      *> digits (fix-queue PB65). BIGV (PIC 9(24)) and SMLV (PIC 9V9(15)) align to 24+15 = 39 digits,
      *> past the Int128 intermediate: the old common-scale alignment WRAPPED silently, so
      *> IF BIGV > SMLV answered FALSE and FUNCTION MIN returned a NEGATIVE value — the content of NO
      *> argument, against §2023:15.63.4 RV1's "the returned value is the content of the argument-1 having
      *> the least value". Now: comparisons ride the exact non-widening CobolNum.Compare (sign split +
      *> the overflow-means-greater magnitude trick), selection compares each argument AT ITS OWN
      *> SCALE, and only the selected value rescales — to the receiver's scale with store semantics.
      *> Derivations: BIGV > SMLV true · MIN = SMLV (2e23 vs 1e-15) · MAX into 9(24) = BIGV exactly ·
      *> MIN into 9V9(15) = SMLV's image · ORD-MIN = 2, ORD-MAX = 1 (§2023:15.71.4/§2023:15.72.4 RV2 ordinals).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65SEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIGV PIC 9(24)    VALUE 200000000000000000000000.
       01 SMLV PIC 9V9(15)  VALUE 0.000000000000001.
       01 RM   PIC 9V9(15).
       01 RB   PIC 9(24).
       01 O1   PIC 9.
01  RB-E PIC ZZZZZZZZZZZZZZZZZZZZZZZ9.
01  RM-E PIC Z9.999999999999999.
01  O1-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           IF BIGV > SMLV DISPLAY "GT=OK" ELSE DISPLAY "GT=BAD" END-IF
           IF SMLV < BIGV DISPLAY "LT=OK" ELSE DISPLAY "LT=BAD" END-IF
           IF FUNCTION MIN(BIGV SMLV) = SMLV
               DISPLAY "MN=OK" ELSE DISPLAY "MN=BAD" END-IF
           COMPUTE RB = FUNCTION MAX(BIGV SMLV)
           MOVE RB TO RB-E
           DISPLAY "CB=" RB-E
           COMPUTE RM = FUNCTION MIN(BIGV SMLV)
           MOVE RM TO RM-E
           DISPLAY "CM=" RM-E
           COMPUTE O1 = FUNCTION ORD-MIN(BIGV SMLV)
           MOVE O1 TO O1-E
           DISPLAY "OM=" O1-E
           COMPUTE O1 = FUNCTION ORD-MAX(BIGV SMLV)
           MOVE O1 TO O1-E
           DISPLAY "OX=" O1-E
           STOP RUN.
