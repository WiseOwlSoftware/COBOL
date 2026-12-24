      *>--- conformance-case
      *> id: w85_pb7024_program_collating_sequence
      *> rules: [1985-GR-VI.4.4.4-2, 1985-GR-VI.4.4.4-5,
      *>    1985-SR-VI.4.5.3-3, 1985-SR-VI.4.5.3-4, 1985-SR-VI.4.5.3-6,
      *>    1985-GR-VI.4.5.4-4, 2014-FMT-12.3.6.1, 2014-RV-15.67.3-2,
      *>    2014-RV-15.65.3-1]
      *> accept: [85, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the program collating
      *> sequence an ALPHABET literal phrase defines. Every line reads
      *> a place the literal phrase fixes, so no native collating
      *> sequence changes it.
      *> §1985:VI.4.4.4 GR5 - PROGRAM COLLATING SEQUENCE IS REV makes
      *>   REV the program collating sequence. §1985:VI.4.5.4 GR4d:
      *>   1) and 2) the literals' order gives ascending places, Z 1,
      *>   B 2, A 3; 6) "K" ALSO "Q" puts both at place 4; M is 5.
      *>   FUNCTION ORD returns "the ordinal position of argument-1 in
      *>   the collating sequence for the program" (§1989:A.2.31.4
      *>   RV1): ORD-Z 1, B 2, A 3, K 4, Q 4, M 5 (Z9).
      *>   ORD-MAX and ORD-MIN of "A" "B" "Z" compare by that sequence:
      *>   the greatest is A, argument 1; the least is Z, argument 3.
      *>   LOW-VALUE is the character of the lowest place in the
      *>   program collating sequence (§1985:VI.4.5.4 GR6): Z.
      *> §1985:VI.4.5.3 SR3, SR4b - each character named once; the
      *>   ALSO literals one character each.
      *> §1985:VI.4.5.3 SR6 - THRU and THROUGH are equivalent: CLASS
      *>   C1 IS "3" THRU "0" and C2 IS "3" THROUGH "0" both hold the
      *>   range's two ends (§1985:VI.4.5.4 GR10), so "0330" is in each.
      *>   Only the ends are read.
      *> §1985:VI.4.4.4 GR2 - the contained program W85PCSI has no
      *>   OBJECT-COMPUTER paragraph; REV applies to it: the same ORD
      *>   values and LOW-VALUE there.
      *> Every number reaches the display through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "B" "A" "K" ALSO "Q" "M"
           CLASS C1 IS "3" THRU "0"
           CLASS C2 IS "3" THROUGH "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC 99 VALUE ZERO.
       01  E2 PIC Z9.
       01  X1 PIC X VALUE SPACE.
       01  WX PIC X(4) VALUE "0330".
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE N2 = FUNCTION ORD ("Z").
           MOVE N2 TO E2.
           DISPLAY "ORD-Z=" E2.
           COMPUTE N2 = FUNCTION ORD ("B").
           MOVE N2 TO E2.
           DISPLAY "ORD-B=" E2.
           COMPUTE N2 = FUNCTION ORD ("A").
           MOVE N2 TO E2.
           DISPLAY "ORD-A=" E2.
           COMPUTE N2 = FUNCTION ORD ("K").
           MOVE N2 TO E2.
           DISPLAY "ORD-K=" E2.
           COMPUTE N2 = FUNCTION ORD ("Q").
           MOVE N2 TO E2.
           DISPLAY "ORD-Q=" E2.
           COMPUTE N2 = FUNCTION ORD ("M").
           MOVE N2 TO E2.
           DISPLAY "ORD-M=" E2.
           COMPUTE N2 = FUNCTION ORD-MAX ("A" "B" "Z").
           MOVE N2 TO E2.
           DISPLAY "ORD-MAX=" E2.
           COMPUTE N2 = FUNCTION ORD-MIN ("A" "B" "Z").
           MOVE N2 TO E2.
           DISPLAY "ORD-MIN=" E2.
           MOVE LOW-VALUE TO X1.
           IF X1 = "Z"
               DISPLAY "LOW-VALUE=Z YES"
           ELSE
               DISPLAY "LOW-VALUE=Z NO".
           IF WX IS C1
               DISPLAY "CLASS THRU YES"
           ELSE
               DISPLAY "CLASS THRU NO".
           IF WX IS C2
               DISPLAY "CLASS THROUGH YES"
           ELSE
               DISPLAY "CLASS THROUGH NO".
           CALL "W85PCSI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PCSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2I PIC 99 VALUE ZERO.
       01  E2I PIC Z9.
       01  X1I PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       P-INNER.
           COMPUTE N2I = FUNCTION ORD ("A").
           MOVE N2I TO E2I.
           DISPLAY "INNER ORD-A=" E2I.
           COMPUTE N2I = FUNCTION ORD ("Q").
           MOVE N2I TO E2I.
           DISPLAY "INNER ORD-Q=" E2I.
           COMPUTE N2I = FUNCTION ORD-MAX ("A" "B" "Z").
           MOVE N2I TO E2I.
           DISPLAY "INNER ORD-MAX=" E2I.
           MOVE LOW-VALUE TO X1I.
           IF X1I = "Z"
               DISPLAY "INNER LOW-VALUE=Z YES"
           ELSE
               DISPLAY "INNER LOW-VALUE=Z NO".
           EXIT PROGRAM.
       END PROGRAM W85PCSI.
       END PROGRAM W85PCS.
