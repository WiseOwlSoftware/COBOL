      *>--- conformance-case
      *> id: pb4594_contained_program_collating_sequence
      *> rules: [GR-12.3.7.4-7, GR-12.3.6.4-1, GR-14.9.40.4-5,
      *>    GR-8.8.4.2.7-p1, 2014-GR-12.3.5.3-1,
      *>    2014-GR-8.8.4.1.1.6-p1, 2014-GR-12.3.6.3-7,
      *>    2014-GR-14.9.36.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4594, PB4613. Fails on the fault that record is of: a
      *> contained program ignores its container's PROGRAM COLLATING
      *> SEQUENCE: in INNER, contained in OUTER whose OBJECT-COMPUTER
      *> names a reversed alphabet, IF A1 > "B" (A1 = "A") is false and
      *> SORT orders BCA as ABC (ISO requires true and CBA).
      *> The OBJECT-COMPUTER clause of OUTER governs INNER too. In
      *> AL-REV, A ranks above every other letter and Z is the lowest
      *> (§2023:12.3.7.4 7) k) 1. b. and 3., both checked with `cite.py
      *> --check`: the literal assigns successive ascending positions
      *> from its leftmost character, and "Any characters of the native
      *> collating sequence that are not specified in the literal phrase
      *> shall assume a position in the collating sequence that is
      *> greater than that of the highest character specified in this
      *> literal phrase"), so in both programs A1 > "B" is true and the
      *> ascending SORT gives CBA. No line of the program compares a
      *> character that the literal of AL-REV does not name.
      *> §2023:12.3.6.4 1): "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the source unit in which they are explicitly
      *> or implicitly specified and to any source unit contained within
      *> that source unit."
      *> §2023:12.3.4 1): "The entries explicitly or implicitly
      *> specified in the configuration section of a source unit that
      *> contains other source units apply to each directly or
      *> indirectly contained source unit." §2023:12.3.3 1): "The
      *> configuration section shall not be specified in a program that
      *> is contained within another program", so INNER cannot state the
      *> clause itself; inheritance is its only source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4594FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL-REV.
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "A".
       01 T VALUE "BCA".
          05 E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           IF A1 > "B" DISPLAY "OUTER A>B" ELSE DISPLAY "OUTER A<B".
           SORT E ON ASCENDING KEY E
           DISPLAY "OUTER " T
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "A".
       01 T VALUE "BCA".
          05 E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           IF A1 > "B" DISPLAY "INNER A>B" ELSE DISPLAY "INNER A<B".
           SORT E ON ASCENDING KEY E
           DISPLAY "INNER " T
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB4594FN.
