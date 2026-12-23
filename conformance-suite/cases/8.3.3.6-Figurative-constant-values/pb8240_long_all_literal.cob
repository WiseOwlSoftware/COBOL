      *>--- conformance-case
      *> id: pb8240_long_all_literal
      *> rules: [GR-8.3.3.6.4-2, 1985-GR-IV.4.2.2.2.3-L2.1,
      *>    2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8240. "the string of characters is repeated
      *> character by character until the size of the resultant
      *> string is greater than or equal to the number of character
      *> positions in the associated data item" (§2023:8.3.3.6.4
      *> GR2), whatever that number is. Each item below has
      *> 8,400,000 character positions, more than the text
      *> constants of one .NET assembly hold, so a compiler that
      *> writes the repeated text as a literal cannot make the
      *> program. The arms: the VALUE clause of an elementary item,
      *> with one character and with three; of a group, whose
      *> members share the string; of the elements of a table; of
      *> an item another item redefines; of a condition-name,
      *> tested and range tested; MOVE ALL to an elementary item
      *> and to a group; the comparison of an item with ALL; and
      *> SPACE, ZERO and QUOTE.
      *> Position p holds character ((p - 1) mod n) + 1 of an
      *> n-character literal. 8,400,000 is a multiple of 3, so
      *> "QRS" ends in S there; it is even, so "GH" starts again in
      *> the group's next member; the last 5-position element of a
      *> table of 8,400,000 starts at position 8,399,996, where
      *> "ABC" stands at its B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8240A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ONE PIC X(8400000) VALUE ALL "Q".
       01 W-THREE PIC X(8400000) VALUE ALL "QRS".
       01 W-GROUP VALUE ALL "GH".
          05 W-G1 PIC X(8400000).
          05 W-G2 PIC X(3).
       01 W-TABLE.
          05 W-E PIC X(10) OCCURS 840000 TIMES VALUE ALL "ABCD".
       01 W-REDEFINED.
          05 W-RI PIC X(8400000) VALUE ALL "MN".
          05 W-RT PIC X(4) VALUE "TAIL".
       01 W-REDEFINING REDEFINES W-REDEFINED PIC X(5).
       01 W-COND PIC X(8400000).
          88 IS-PQ VALUE ALL "PQ".
          88 IS-A-TO-C VALUE ALL "A" THRU ALL "C".
       01 W-MOVED-GROUP.
          05 W-M PIC X(5) OCCURS 1680000 TIMES.
       01 W-SPACE PIC X(8400000) VALUE SPACE.
       01 W-ZERO PIC X(8400000) VALUE ZERO.
       01 W-QUOTE PIC X(8400000) VALUE QUOTE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ONE " W-ONE (1:2) W-ONE (8400000:1).
           DISPLAY "THREE " W-THREE (1:4) " " W-THREE (8399998:3).
           DISPLAY "GROUP " W-G1 (8399999:2) " " W-G2.
           DISPLAY "TABLE " W-E (1) " " W-E (840000).
           DISPLAY "REDEFINED " W-RI (8399999:2) W-RT " "
               W-REDEFINING.
           MOVE ALL "PQ" TO W-COND.
           IF IS-PQ DISPLAY "PQ" END-IF.
           IF NOT IS-A-TO-C DISPLAY "NOT A TO C" END-IF.
           DISPLAY "MOVED " W-COND (8399999:2).
           MOVE ALL "B" TO W-COND.
           IF IS-A-TO-C DISPLAY "A TO C" END-IF.
           MOVE ALL "ABC" TO W-MOVED-GROUP.
           DISPLAY "GROUP MOVE " W-M (1) " " W-M (1680000).
           IF W-THREE = ALL "QRS" DISPLAY "EQUAL" END-IF.
           IF W-THREE = ALL "QRT" DISPLAY "WRONG" END-IF.
           DISPLAY "SPACE [" W-SPACE (8400000:1) "]".
           DISPLAY "ZERO " W-ZERO (8399999:2).
           IF W-QUOTE = QUOTE DISPLAY "QUOTE" END-IF.
           STOP RUN.
