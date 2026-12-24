      *>--- conformance-case
      *> id: suite14_evaluate_range_of_groups
      *> rules: [SR-14.9.13.3-9, 2014-SR-14.9.12.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.12.2 SR9: "Neither identifier-3 nor identifier-4
      *> shall reference a variable-length group."
      *> The legal side: LO, a group of two elementary items, and HI, a
      *> group with an occurs-depending table, are fixed-length groups
      *> (§2014:8.5.1.9), and they are the two ends of a range. The
      *> range names the alphabet STD-ALPH, which is STANDARD-1, so the
      *> order of the characters is that of the standard and not the
      *> implementor's. LO is B2 and HI, with two occurrences, D4: B2,
      *> C0 and D4 are in the range, A9 and D5 are not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EVRGR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPH IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LO.
           05  LO-1 PIC X VALUE "B".
           05  LO-2 PIC 9 VALUE 2.
       01  N PIC 9 VALUE 3.
       01  HI.
           05  HI-T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       01  W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "D4Z" TO HI
           MOVE 2 TO N
           MOVE "A9" TO W
           PERFORM TRY-P
           MOVE "B2" TO W
           PERFORM TRY-P
           MOVE "C0" TO W
           PERFORM TRY-P
           MOVE "D4" TO W
           PERFORM TRY-P
           MOVE "D5" TO W
           PERFORM TRY-P
           STOP RUN.
       TRY-P.
           EVALUATE W
               WHEN LO THRU HI IN STD-ALPH
                   DISPLAY W " IN"
               WHEN OTHER
                   DISPLAY W " OUT"
           END-EVALUATE.
