      *>--- conformance-case
      *> id: pb7029-blank-when-zero-display-items-85
      *> rules: [1985-SR-VI.5.4.3-2, 1985-SR-VI.5.4.3-1,
      *>    1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.4.3 SR2, "The numeric or numeric edited data description entry to which the BLANK WHEN
      *> ZERO clause applies must be described, either implicitly or explicitly, as USAGE IS DISPLAY."
      *> BZ-N is a numeric item that is DISPLAY implicitly, BZ-E a numeric edited item with an explicit
      *> USAGE IS DISPLAY. §1985:VI.5.4.4 GR1, "When the BLANK WHEN ZERO clause is used, the item will
      *> contain nothing but spaces if the value of the item is zero." Expected: after moving 0 to each,
      *> BZ-N shows three spaces and BZ-E six; after moving 5 and 1.5, BZ-N shows "005" and BZ-E
      *> "  1.50" (zero suppression of ZZ9.99 places the 1 in the third position).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BZ-N PIC 9(3) BLANK WHEN ZERO.
       01  BZ-E PIC ZZ9.99 USAGE IS DISPLAY BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO BZ-N BZ-E.
           DISPLAY "[" BZ-N "][" BZ-E "]".
           MOVE 5 TO BZ-N.
           MOVE 1.5 TO BZ-E.
           DISPLAY "[" BZ-N "][" BZ-E "]".
           STOP RUN.
