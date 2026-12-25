      *>--- conformance-case
      *> id: copy-replacing-order-of-the-comparison-85
      *> rules: [1985-GR-XII.2.4-5]
      *> accept: [85]
      *> files: [CPYORD85.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR5, the comparison of COPY REPLACING. W-A holds
      *> A and W-B holds B.
      *> Line 1, e: "The library text word immediately following the
      *> rightmost text word that participated in the match is then
      *> considered as the leftmost text word", so the W-B that replaces
      *> W-A is not compared again: BA. Operands applied one after the
      *> other over the whole text give AA.
      *> Line 2, a: the comparison begins with the first operand "that
      *> was specified in the REPLACING phrase". "ONE" stands before the
      *> pair of words, which matches too: 1TWO. The longest match gives
      *> LONGEST.
      *> Line 3, b: "each occurrence of a separator comma, semicolon, or
      *> space in pseudo-text-1 or in the library text is considered to
      *> be a single space". The semicolon stands in pseudo-text-1 and a
      *> space in the library text (unmatched: PQ).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  W-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYORD85 REPLACING
               W-A BY W-B
               W-B BY W-A
               "ONE" BY "1"
               =="ONE" "TWO"== BY =="LONGEST"==
               =="P"; "Q"== BY =="PQ-JOINED"==.
           STOP RUN.
