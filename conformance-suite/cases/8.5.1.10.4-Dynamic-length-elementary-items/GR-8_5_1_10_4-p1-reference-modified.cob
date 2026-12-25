      *>--- conformance-case
      *> id: GR-8_5_1_10_4-p1-reference-modified
      *> rules: [GR-8.5.1.10.4-p1, 2014-GR-8.5.1.7.3-p1,
      *>    GR-8.5.1.10.4-p2, 2014-GR-8.5.1.7.3-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.10.4 p1, §2014:8.5.1.7.3 p1: a dynamic-length
      *> elementary item that is "reference-modified is treated as a
      *> fixed-length data item whose length is the dynamic-length
      *> elementary item's current length." A reference modifier without
      *> a length goes to that end, not to the LIMIT of 20.
      *> Derivation: D holds ABCDEFGH, so D (3:) is the 6 characters
      *> CDEFGH; then D holds XYZ, and D (2:) is the 2 characters YZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC X DYNAMIC LENGTH LIMIT IS 20.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFGH" TO D
           MOVE FUNCTION LENGTH (D (3:)) TO L-E
           DISPLAY L-E " [" D (3:) "]"
           MOVE "XYZ" TO D
           MOVE FUNCTION LENGTH (D (2:)) TO L-E
           DISPLAY L-E " [" D (2:) "]"
           MOVE "ABCDEFGH" TO D
           MOVE "xyz" TO D (2:2)
           MOVE FUNCTION LENGTH (D) TO L-E
           DISPLAY L-E " [" D "]"
           MOVE "Q" TO D (3:)
           MOVE FUNCTION LENGTH (D) TO L-E
           DISPLAY L-E " [" D "]"
           STOP RUN.
