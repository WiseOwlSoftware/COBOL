*>--- conformance-case
*> id: synchronized_group_applies_to_its_items
*> rules: [SR-13.18.55.3-1, GR-13.18.55.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.55.3 SR1: "The SYNCHRONIZED clause may be specified for
*> group and elementary items." §2023:13.18.55.4 GR1: "When this clause is
*> specified for a group item, it is treated as though it had instead been
*> separately specified for each of the subordinate elementary items for
*> which this clause is permitted."
*> A synchronized bit item has at least a byte of its own (GR2), so G has
*> two bytes or more; P, the same group without the clause, has its two
*> bits in one byte. The items of H stand in a group of their own, H1, and
*> are subordinate to H too: two bytes or more. E shows the clause of an elementary item.
*> T has three items, each with a byte of its own: three bytes or more. With the
*> clause for the first or the last of them only it would have two.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYNCGRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  P.
    05  P1 PIC 1 USAGE BIT.
    05  P2 PIC 1 USAGE BIT.
01  G SYNCHRONIZED.
    05  G1 PIC 1 USAGE BIT.
    05  G2 PIC 1 USAGE BIT.
01  E.
    05  E1 PIC 1 USAGE BIT SYNCHRONIZED.
    05  E2 PIC 1 USAGE BIT SYNCHRONIZED.
01  H SYNCHRONIZED.
    05  H1.
        10  H1A PIC 1 USAGE BIT.
        10  H1B PIC 1 USAGE BIT.
01  T SYNCHRONIZED.
    05  T1 PIC 1 USAGE BIT.
    05  T2 PIC 1 USAGE BIT.
    05  T3 PIC 1 USAGE BIT.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BYTE-LENGTH (P) < 2 DISPLAY "P: ONE BYTE" ELSE DISPLAY "P: MORE" END-IF
    IF FUNCTION BYTE-LENGTH (G) < 2 DISPLAY "G: ONE BYTE" ELSE DISPLAY "G: MORE" END-IF
    IF FUNCTION BYTE-LENGTH (E) = FUNCTION BYTE-LENGTH (G) DISPLAY "E AS G" ELSE DISPLAY "E NOT AS G" END-IF
    IF FUNCTION BYTE-LENGTH (H) < 2 DISPLAY "H: ONE BYTE" ELSE DISPLAY "H: MORE" END-IF
    IF FUNCTION BYTE-LENGTH (T) < 3 DISPLAY "T: SHARED" ELSE DISPLAY "T: EACH ITS OWN" END-IF
    STOP RUN.
