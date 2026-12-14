      *>--- conformance-case
      *> id: w85_pb7024_text_word
      *> rules: [1985-GR-III.2-L4.3, 1985-GR-III.2-p316]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:III.2 p316: a text word is "A character
      *> or a sequence of contiguous characters between margin A and
      *> margin R"; item (3) (§1985:III.2 GRL4.3): "Any other sequence
      *> of contiguous COBOL characters except comment lines and the
      *> word 'COPY', bounded by separators, which is neither a
      *> separator nor a literal. One or both of the bounding
      *> separators may be a pseudo-text delimiter." REPLACE matches
      *> text words
      *> (§1985:XII.3.4 GR7: comment lines "are ignored for purposes of
      *> matching"). Portable: no column past 72, no numeric DISPLAY, no
      *> collating sequence.
      *> R1: pseudo-text-1 "TO W-A" (W-A bounded by a separator and a
      *> pseudo-text delimiter) matches TO and W-A split by a comment
      *> line, so the MOVE stores into W-B: A=0 B=X.
      *> R2: W-AB is one text word, not W-A, so TO W-AB is not matched
      *> and W-AB receives Y: AB=Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85TXTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A          PIC X VALUE "0".
       01  W-B          PIC X VALUE "0".
       01  W-AB         PIC X VALUE "0".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==TO W-A== BY ==TO W-B==.
           MOVE "X" TO
      *    A COMMENT LINE BETWEEN THE TWO TEXT WORDS
               W-A.
           MOVE "Y" TO W-AB.
           REPLACE OFF.
           DISPLAY "A=" W-A " B=" W-B " AB=" W-AB.
           STOP RUN.
