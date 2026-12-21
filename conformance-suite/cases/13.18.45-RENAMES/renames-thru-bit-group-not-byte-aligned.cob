      *>--- conformance-case
      *> id: renames-thru-bit-group-not-byte-aligned
      *> rules: [SR-13.18.45.3-10]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.45.3 SR10: "The area described by data-name-2
      *> THROUGH data-name-3 shall define an integral number of bytes."
      *> BG is a bit group item immediately following the elementary bit
      *> data item P of the same level, so it is aligned "at the next
      *> bit position in storage" (§2023:8.5.1.6.3): it begins at the
      *> third bit of S's first byte. T1 THRU T2 is 8 bits, but they lie
      *> in parts of two bytes, so the area defines no whole byte and
      *> data-name-1, "an alphanumeric group item" over it (§2023:
      *> 13.18.45.4 GR2), would have no first byte. The sibling of
      *> renames-thru-bit-area-not-byte-aligned through a bit group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNBITGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 P PIC 1(2) USAGE BIT VALUE B"11".
          05 BG GROUP-USAGE BIT.
             10 T1 PIC 1(2) VALUE B"01".
             10 T2 PIC 1(6) VALUE B"101010".
          05 SQ PIC X VALUE "Q".
       66 RT RENAMES T1 THRU T2.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
