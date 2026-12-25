      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-5
      *> rules: [2002-GR-14.8.19.3-5, 2014-GR-14.9.19.3-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.3 GR5 a) (§2014:14.9.19.3 GR5 a)): the receiving
      *> operands do not include "elementary data items with an
      *> explicit or implicit FILLER clause" if the FILLER phrase is
      *> not specified, nor "Any elementary data item subordinate to
      *> identifier-1 whose data description entry contains a REDEFINES
      *> or RENAMES clause". So XYZ stays until WITH FILLER is written,
      *> N becomes 00 and not the spaces of R, and HN becomes 00 and
      *> not the spaces that the alphanumeric item HR would give.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INITFIL.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 G.
000600    05 A PIC X(3) VALUE "ABC".
000700    05 FILLER PIC X(3) VALUE "XYZ".
000800    05 N PIC 9(2) VALUE 42.
000900    05 R REDEFINES N PIC X(2).
000910 01 H.
000920    05 HN PIC 9(2) VALUE 42.
000930    05 HA PIC X(2) VALUE "QR".
000940 66 HR RENAMES HN THRU HA.
001000 PROCEDURE DIVISION.
001100     INITIALIZE G.
001200     DISPLAY "[" G "]".
001300     INITIALIZE G WITH FILLER.
001400     DISPLAY "[" G "]".
001410     INITIALIZE H.
001420     DISPLAY "[" H "]".
001500     STOP RUN.
