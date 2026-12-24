      *>--- conformance-case
      *> id: pb7028_segment_number_85
      *> rules: [1985-SR-III.2-p279]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:III.2 p279 (cite.py: OK):
      *> "Segment-Number. A user-defined word which classifies sections
      *> in the Procedure Division for purposes of segmentation.
      *> Segment-numbers may contain only the characters '0','1', ... ,
      *> '9'. A segment-number may be expressed either as a one or two
      *> digit number." Segment- numbers need not be unique: "a given
      *> specification of a segment-number or level-number may be
      *> identical to any other segment-number or level-number"
      *> (§1985:IV.4.2.2.1.1 p5, cite.py: OK).
      *> The Procedure Division below gives its sections the
      *> segment-numbers 0 and 7 (one digit), 49 and 49 again (two
      *> digits, a repeat), 05 (two digits with a leading zero).
      *> Segment-numbers classify the sections for overlaying only and
      *> leave the order of execution to the procedure: the sections are
      *> performed one by one.
      *> Derivation: MAIN-PARA performs S7, S49A, S49B and S05 in that
      *> order, each showing its name, then shows END.
      *> How it can fail: a compiler that rejects a one-digit or a
      *> repeated segment-number, or lets the number change which
      *> section a PERFORM runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SEG.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       MAIN-PARA.
           PERFORM S7.
           PERFORM S49A.
           PERFORM S49B.
           PERFORM S05.
           DISPLAY "END".
           STOP RUN.
       S7 SECTION 7.
       S7-P.
           DISPLAY "S7".
       S49A SECTION 49.
       S49A-P.
           DISPLAY "S49A".
       S49B SECTION 49.
       S49B-P.
           DISPLAY "S49B".
       S05 SECTION 05.
       S05-P.
           DISPLAY "S05".
