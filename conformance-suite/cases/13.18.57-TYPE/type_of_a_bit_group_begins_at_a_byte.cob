*>--- conformance-case
*> id: type_of_a_bit_group_begins_at_a_byte
*> rules: [2002-GR-13.16.55.3-2, 2014-GR-13.18.57.3-2, GR-13.18.57.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.57.4 GR2 d): "the subject of the entry is aligned as though
*> it were a level 1 item." The rule is GR2 of §2014:13.18.57.3 and
*> §2002:13.16.55.3.
*> Both records have a bit and a bit group of two bits. The group written
*> in place follows the bit in the same byte (§2023:8.5.1.6.3). The group
*> that takes its description from a type begins at a byte of its own, as a
*> level 1 item does, so the record has more than one byte.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPEBITS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T TYPEDEF GROUP-USAGE IS BIT.
    05  T1 PIC 1.
    05  T2 PIC 1.
01  R1.
    05  A1 PIC 1 USAGE BIT.
    05  G1 GROUP-USAGE IS BIT.
        10  B1 PIC 1.
        10  B2 PIC 1.
01  R2.
    05  A2 PIC 1 USAGE BIT.
    05  G2 TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BYTE-LENGTH (R1) = 1 DISPLAY "IN PLACE: ONE BYTE" ELSE DISPLAY "IN PLACE: MORE" END-IF
    IF FUNCTION BYTE-LENGTH (R2) = 1 DISPLAY "BY TYPE: ONE BYTE" ELSE DISPLAY "BY TYPE: MORE" END-IF
    STOP RUN.
