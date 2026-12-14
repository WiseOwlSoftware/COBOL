      *>--- conformance-case
      *> id: w85_pb7024_reference_format
      *> rules: [1985-SR-IV.7.1-p3, 1985-SR-IV.7.2-p9,
      *>    1985-SR-IV.7.2-p10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. Nothing lies past column 72, so where margin R
      *> lies (§1985:C.2 item 7) changes no line.
      *> §1985:IV.7.1: the four divisions in their order, each in
      *> reference format.
      *> §1985:IV.7.2 p9, area A is positions 8 to 11: the level number
      *> 01 begins in position 8 and the paragraph-name P2 in position
      *> 11, so P2 is a paragraph and PERFORM P2 runs it: "2 P2".
      *> §1985:IV.7.2 p10, area B begins right of margin B: the
      *> statements beginning in position 12 are statements of
      *> paragraph P1 ("1 AAAABBBB", "3 B12"), and 05 begins in area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85RFMT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "1 " A B.
           PERFORM P2.
           DISPLAY "3 B12".
           STOP RUN.
          P2. DISPLAY "2 P2".
