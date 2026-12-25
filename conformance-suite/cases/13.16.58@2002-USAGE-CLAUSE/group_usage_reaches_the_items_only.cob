      *>--- conformance-case
      *> id: group_usage_reaches_the_items_only
      *> rules: [2002-GR-13.16.58.3-1, GR-13.18.60.4-1,
      *>    2014-GR-13.18.60.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR1: a USAGE clause at a group level
      *> "applies only to each elementary item in the group and not
      *> to the group itself". The items are what the clause says:
      *> B1 is a binary item that holds -99999 and is computed
      *> with, N1 national, equal to a national literal.
      *> The groups are alphanumeric, so the length of a group is a
      *> number of alphanumeric positions (§2002:15.39.3 RV3):
      *> times the bytes of one, that is its BYTE-LENGTH, whatever
      *> the sizes are: GB, GN and GT. A national group of the same
      *> item, GU, whose GROUP-USAGE clause does describe the
      *> group, has the length 3; a bit group, GV, the length 8.
      *> Fails if the items are left DISPLAY, or if the group is
      *> made national or bit: its length would be 3 or 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GB USAGE IS BINARY.
           05  B1 PIC S9(5).
           05  B2 PIC 9(3).
       01  GN USAGE IS NATIONAL.
           05  N1 PIC N(3).
       01  GU GROUP-USAGE IS NATIONAL.
           05  N2 PIC N(3).
       01  GT USAGE IS BIT.
           05  T1 PIC 1(4).
           05  T2 PIC 1(4).
       01  GV GROUP-USAGE IS BIT.
           05  T3 PIC 1(4).
           05  T4 PIC 1(4).
       01  E PIC -(5)9.
       01  A1 PIC X.
       01  ONE PIC 9.
       01  L PIC 9.
       01  L-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH (A1) TO ONE
           MOVE -99999 TO B1
           MOVE 2 TO B2
           ADD B2 TO B1
           MOVE B1 TO E
           DISPLAY E
           MOVE N"ABC" TO N1 N2
           IF N1 = N"ABC"
               DISPLAY "NATIONAL ITEM"
           ELSE
               DISPLAY "WRONG: NATIONAL ITEM"
           END-IF
           IF FUNCTION LENGTH (GB) * ONE = FUNCTION BYTE-LENGTH (GB)
               DISPLAY "BINARY ITEMS, ALPHANUMERIC GROUP"
           ELSE
               DISPLAY "WRONG: BINARY ITEMS, ALPHANUMERIC GROUP"
           END-IF
           IF FUNCTION LENGTH (GN) * ONE = FUNCTION BYTE-LENGTH (GN)
               DISPLAY "NATIONAL ITEM, ALPHANUMERIC GROUP"
           ELSE
               DISPLAY "WRONG: NATIONAL ITEM, ALPHANUMERIC GROUP"
           END-IF
           IF FUNCTION LENGTH (GT) * ONE = FUNCTION BYTE-LENGTH (GT)
               DISPLAY "BIT ITEMS, ALPHANUMERIC GROUP"
           ELSE
               DISPLAY "WRONG: BIT ITEMS, ALPHANUMERIC GROUP"
           END-IF
           MOVE FUNCTION LENGTH (GU) TO L
           MOVE L TO L-X
           DISPLAY "NATIONAL GROUP " L-X
           MOVE FUNCTION LENGTH (GV) TO L
           MOVE L TO L-X
           DISPLAY "BIT GROUP " L-X
           STOP RUN.
