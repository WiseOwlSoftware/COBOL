      *>--- conformance-case
      *> id: pb7197-comment-entries-on-two-lines-85
      *> rules: [1985-FMT-VI.3.2.1.1, 1985-FMT-IV.6.1.3.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2.1.1 (Structure): each of the paragraphs AUTHOR,
      *> INSTALLATION, DATE-WRITTEN and SECURITY is written with a
      *> comment-entry repeated, the entry on the paragraph's line and
      *> on the line after it. §1985:VI.3.2.1.2 SR1: "the comment-entry
      *> may be contained on one or more lines". A comment-entry is no
      *> part of the executable program, so the program runs as if the
      *> paragraphs held no entry.
      *> Expected: the one line the Procedure Division displays.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTLINES.
       AUTHOR. A TESTER OF THE
           IDENTIFICATION DIVISION.
       INSTALLATION. AUDIT LAB ON
           THE SECOND FLOOR.
       DATE-WRITTEN. JANUARY 1 1990 BEGUN AND
           FINISHED ON ONE DAY.
       SECURITY. NONE IS NEEDED, AND
           NONE IS ASKED.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "COMMENT ENTRIES OK".
           STOP RUN.
