      *>--- conformance-case
      *> id: strong_group_starts_at_its_boolean_item
      *> rules: [2002-GR-8.5.1.5.5-p2, 2014-GR-8.5.1.5.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.5 and §2014:8.5.1.5.5: "The alignment of the
      *> group shall be coincident with the first item when that item
      *> is a national group item or a data item of class boolean,
      *> object, or pointer", and the items are aligned so that the
      *> essential characteristics of the type are preserved: "the
      *> relative positions and lengths of the elementary items
      *> defined in the type declaration" (§2002:8.5.3, §2014:8.5.3).
      *> R begins with its three bits, so X starts at its second
      *> character position and R has four; the MOVE of a group
      *> converts nothing. S1 and S2 are of one type at two places
      *> of one group: they have one length and one content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 B PIC 1(3) USAGE BIT.
          05 X PIC X(3).
       01 R TYPE T.
       01 A PIC X(4).
       01 N TYPEDEF STRONG.
          05 NB PIC 1(8) USAGE BIT.
          05 NX PIC X.
       01 W TYPEDEF STRONG.
          05 W1 PIC X.
          05 S1 TYPE N.
          05 W2 PIC XX.
          05 S2 TYPE N.
       01 G TYPE W.
       01 A1 PIC X(4).
       01 A2 PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           MOVE B"101" TO B OF R
           MOVE "ABC" TO X OF R
           MOVE R TO A
           DISPLAY A (2:3)
           IF FUNCTION BYTE-LENGTH (R) = FUNCTION BYTE-LENGTH (A)
               DISPLAY "FOUR"
           ELSE
               DISPLAY "NOT FOUR"
           END-IF
           MOVE B"01000001" TO NB OF S1 OF G NB OF S2 OF G
           MOVE "Z" TO NX OF S1 OF G NX OF S2 OF G
           MOVE S1 OF G TO A1
           MOVE S2 OF G TO A2
           IF A1 = A2
               DISPLAY "SAME CONTENT"
           ELSE
               DISPLAY "OTHER CONTENT"
           END-IF
           IF FUNCTION BYTE-LENGTH (S1 OF G) =
              FUNCTION BYTE-LENGTH (S2 OF G)
               DISPLAY "SAME LENGTH"
           ELSE
               DISPLAY "OTHER LENGTH"
           END-IF
           STOP RUN.
