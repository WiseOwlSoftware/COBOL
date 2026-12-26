      *>--- conformance-case
      *> id: display_begins_at_the_left
      *> rules: [GR-14.9.11.4-5, 2014-GR-14.9.10.3-5,
      *>    2002-GR-14.8.10.3-5, 1985-GR-VI.6.10.4-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.10.3 GR5: an item longer than one data transfer is
      *> divided, and "the data beginning with the leftmost character
      *> is stored aligned to the left in the receiving device"; one
      *> that is shorter "is stored aligned to the left in the
      *> receiving device".
      *> The size of a transfer is the implementor's (GR2), but the
      *> output of this item is the same for each: A is its first
      *> character and 8999 spaces follow. If the item fits (GR4, GR5b)
      *> A stands at the left of the line. If it does not (GR5a), A
      *> stands at the left of the first transfer, and the others hold
      *> spaces only. The suite compares without trailing spaces and
      *> without the empty lines at the end, so this is the last
      *> DISPLAY.
      *> It fails where an item is divided from its right end, or a
      *> transfer is aligned to the right. Not shown: that the rest of a
      *> long item is transferred at all, and where it is divided. An
      *> implementation with no limit passes by GR4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPLEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LONG-ITEM PIC X(9000) VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "B"
           DISPLAY LONG-ITEM
           STOP RUN.
