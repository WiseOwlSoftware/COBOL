      *>--- conformance-case
      *> id: w85_pb7024_segment_limit_collating
      *> rules: [1985-FMT-XVI.2.2.2, 1985-GR-XVI.2.2.4-1,
      *>    1985-GR-XVI.2.2.4-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module, segment-limit-removed-2002, segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of the Segmentation
      *> module's OBJECT-COMPUTER paragraph. §1985:XVI.2.2.2 - the
      *> format with both PROGRAM COLLATING SEQUENCE and SEGMENT-LIMIT
      *> (segment-number 1 through 49, §1985:XVI.2.3.3 SR1).
      *> §1985:XVI.2.2.4 GR2 sends the collating sequence to the
      *> Nucleus rules: REV IS "C" "B" "A" is the program collating
      *> sequence (§1985:VI.4.4.4 GR5), places C 1, B 2, A 3
      *> (§1985:VI.4.5.4 GR4d). FUNCTION ORD returns "the ordinal
      *> position of argument-1 in the collating sequence for the
      *> program" (§1989:A.2.31.4 RV1): ORD ("A") is 3; ORD-MAX of
      *> "A" "B" "C" is argument 1 (A is the greatest); LOW-VALUE is
      *> C, the lowest place (§1985:VI.4.5.4 GR6). The fixed
      *> overlayable segment 40 (between the limit 10 and 49) reads
      *> the same sequence. Only listed places are read.
      *> §1985:XVI.2.2.4 GR1 - the clauses apply to the contained
      *> program W85SEGI too: the same ORD, ORD-MAX and LOW-VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV
           SEGMENT-LIMIT IS 10.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC 99 VALUE ZERO.
       01  E2 PIC Z9.
       01  X1 PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       MAIN-PARA.
           COMPUTE N2 = FUNCTION ORD ("A").
           MOVE N2 TO E2.
           DISPLAY "OUTER ORD-A=" E2.
           COMPUTE N2 = FUNCTION ORD-MAX ("A" "B" "C").
           MOVE N2 TO E2.
           DISPLAY "OUTER ORD-MAX=" E2.
           MOVE LOW-VALUE TO X1.
           IF X1 = "C"
               DISPLAY "OUTER LOW-VALUE=C YES"
           ELSE
               DISPLAY "OUTER LOW-VALUE=C NO".
           PERFORM SEG-40.
           CALL "W85SEGI".
           STOP RUN.
       SEG-40 SECTION 40.
       SEG-40-PARA.
           COMPUTE N2 = FUNCTION ORD ("B").
           MOVE N2 TO E2.
           DISPLAY "SEG40 ORD-B=" E2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEGI.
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
           COMPUTE N2I = FUNCTION ORD-MAX ("A" "B" "C").
           MOVE N2I TO E2I.
           DISPLAY "INNER ORD-MAX=" E2I.
           MOVE LOW-VALUE TO X1I.
           IF X1I = "C"
               DISPLAY "INNER LOW-VALUE=C YES"
           ELSE
               DISPLAY "INNER LOW-VALUE=C NO".
           EXIT PROGRAM.
       END PROGRAM W85SEGI.
       END PROGRAM W85SEG.
