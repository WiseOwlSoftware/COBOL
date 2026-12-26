      *>--- conformance-case
      *> id: inspect-of-an-item-described-usage-display-85
      *> rules: [1985-SR-VI.6.18.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR1: identifier-1 is described, "implicitly or
      *> explicitly, as USAGE IS DISPLAY". D and G say it explicitly,
      *> G as a group. 1213 has two 1s, and 1121 has three. A compiler
      *> that takes only an item without a USAGE clause refuses both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPUSE85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9(4) USAGE IS DISPLAY VALUE 1213.
       01  G USAGE IS DISPLAY.
           05 G1 PIC 9(2) VALUE 11.
           05 G2 PIC 9(2) VALUE 21.
       01  N PIC 9 VALUE 0.
       01  M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT D TALLYING N FOR ALL "1".
           INSPECT G TALLYING M FOR ALL "1".
           IF N = 2 DISPLAY "ITEM" ELSE DISPLAY "NOT 2".
           IF M = 3 DISPLAY "GROUP" ELSE DISPLAY "NOT 3".
           STOP RUN.
