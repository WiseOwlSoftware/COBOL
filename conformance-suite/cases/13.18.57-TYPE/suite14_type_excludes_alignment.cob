      *>--- conformance-case
      *> id: suite14_type_excludes_alignment
      *> rules: [GR-13.18.57.4-1, 2014-GR-13.18.57.3-1,
      *>    2002-GR-13.16.55.3-1, GR-13.18.57.4-2,
      *>    2014-GR-13.18.57.3-2, 2002-GR-13.16.55.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.57.3 GR1: "excluding the level-number, name,
      *> alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF clauses
      *> specified for type-name-1"
      *> The ALIGNED clause of the type declaration is not carried to
      *> G-B, so G-B is the bit after G-A and the group has one byte.
      *> H-B has the clause in its own entry and starts a second byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1691DGO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF PIC 1 USAGE BIT ALIGNED.
       01 G.
          05 G-A PIC 1 USAGE BIT.
          05 G-B TYPE T.
       01 H.
          05 H-A PIC 1 USAGE BIT.
          05 H-B PIC 1 USAGE BIT ALIGNED.
       01 E PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH(G) TO E
           DISPLAY E
           MOVE FUNCTION BYTE-LENGTH(H) TO E
           DISPLAY E
           STOP RUN.
