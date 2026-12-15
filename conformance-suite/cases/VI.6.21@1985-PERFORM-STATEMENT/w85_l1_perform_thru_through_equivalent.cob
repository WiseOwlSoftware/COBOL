      *>--- conformance-case
      *> id: w85_l1_perform_thru_through_equivalent
      *> rules: [1985-SR-VI.6.21.3-6]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_perform_thru_through_equivalent, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.21.3 SR6 "The words THROUGH and THRU are
      *>     equivalent."
      *> ISO §2023:14.9.28.3 SR10 — "The words THROUGH and THRU are
      *> equivalent." (FORMAT 1.)
      *>
      *> A rule that states an EQUIVALENCE is directly testable: write
      *> the construct both ways over the same paragraphs and assert
      *> the two results are identical. That is a stronger assertion
      *> than pinning one answer, because it fails if EITHER spelling
      *> drifts. ⛔ Each line also PRINTS the shared value, so the
      *> assertion cannot pass VACUOUSLY — two ranges that both ran
      *> nothing, or both ran the whole source unit, would still print
      *> "OK", and the printed value is what makes that visible.
      *>
      *> The paragraphs add distinct decimal weights (100 / 10 / 1), so
      *> the printed total NAMES the paragraphs that ran:
      *>   FULL  P1 THRU P3 -> 111 (all three; §2023:14.9.28.4 GR5b
      *>         returns "after the last statement of procedure-name-2")
      *>   PART  P1 THRU P2 -> 110 (P3 must NOT run — a range that
      *>         ran to the end of the source unit would print 111)
      *>   LOOP  Q1 THRU Q2 UNTIL K > 2 — the range combined with the
      *>         Format-1 until-phrase, so the equivalence is asserted
      *>         where the range is RE-ENTERED. Q2 bumps K, so
      *>         §2023:14.9.28.4 GR10 gives three passes before K > 2 holds:
      *>         3 x 110 = 330.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFTH1085.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT  PIC 9(4) VALUE 0.
       01 R-FT PIC 9(4) VALUE 0.
       01 R-FH PIC 9(4) VALUE 0.
       01 R-PT PIC 9(4) VALUE 0.
       01 R-PH PIC 9(4) VALUE 0.
       01 R-LT PIC 9(4) VALUE 0.
       01 R-LH PIC 9(4) VALUE 0.
       01 K    PIC 9(2) VALUE 0.
       01  R-FT-E PIC ZZZ9.
       01  R-FH-E PIC ZZZ9.
       01  R-PT-E PIC ZZZ9.
       01  R-PH-E PIC ZZZ9.
       01  R-LT-E PIC ZZZ9.
       01  R-LH-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
      *> The FULL range, both spellings.
           MOVE 0 TO TGT.
           PERFORM P1 THRU P3.
           MOVE TGT TO R-FT.
           MOVE 0 TO TGT.
           PERFORM P1 THROUGH P3.
           MOVE TGT TO R-FH.
           IF R-FT = R-FH
               MOVE R-FT TO R-FT-E
               DISPLAY "SR10-FULL=OK " R-FT-E
           ELSE
               MOVE R-FT TO R-FT-E
               MOVE R-FH TO R-FH-E
               DISPLAY "SR10-FULL=BAD " R-FT-E " " R-FH-E
           END-IF.
      *> A range that STOPS SHORT, both spellings.
           MOVE 0 TO TGT.
           PERFORM P1 THRU P2.
           MOVE TGT TO R-PT.
           MOVE 0 TO TGT.
           PERFORM P1 THROUGH P2.
           MOVE TGT TO R-PH.
           IF R-PT = R-PH
               MOVE R-PT TO R-PT-E
               DISPLAY "SR10-PART=OK " R-PT-E
           ELSE
               MOVE R-PT TO R-PT-E
               MOVE R-PH TO R-PH-E
               DISPLAY "SR10-PART=BAD " R-PT-E " " R-PH-E
           END-IF.
      *> The range under an until-phrase, both spellings.
           MOVE 0 TO TGT.
           MOVE 0 TO K.
           PERFORM Q1 THRU Q2 UNTIL K > 2.
           MOVE TGT TO R-LT.
           MOVE 0 TO TGT.
           MOVE 0 TO K.
           PERFORM Q1 THROUGH Q2 UNTIL K > 2.
           MOVE TGT TO R-LH.
           IF R-LT = R-LH
               MOVE R-LT TO R-LT-E
               DISPLAY "SR10-LOOP=OK " R-LT-E
           ELSE
               MOVE R-LT TO R-LT-E
               MOVE R-LH TO R-LH-E
               DISPLAY "SR10-LOOP=BAD " R-LT-E " " R-LH-E
           END-IF.
           STOP RUN.

       P1.
           ADD 100 TO TGT.
       P2.
           ADD 10 TO TGT.
       P3.
           ADD 1 TO TGT.
       Q1.
           ADD 100 TO TGT.
       Q2.
           ADD 10 TO TGT.
           ADD 1 TO K.
