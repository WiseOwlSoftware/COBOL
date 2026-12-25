      *>--- conformance-case
      *> id: suite02_occurs_depending_length_every_group_kind
      *> rules: [2002-GR-13.16.36.3-8, 2014-GR-13.18.38.3-8,
      *>    GR-13.18.38.4-8, GR-8.5.4-1, 2014-GR-8.5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR8 (§2014:13.18.38.3 GR8,
      *> §2002:13.16.36.3 GR8): a group with a variable-occurrence
      *> table has the length its data-name-1 gives when the
      *> data-name is outside the group, as sender and as receiver,
      *> and when the data-name is inside the group the receiver
      *> has the maximum length. G is an alphanumeric group, H one
      *> with its count inside, GN a national group, GB a bit group
      *> and GS a strongly-typed group. K has an elementary item
      *> before its table, so with no occurrence it has the length 1
      *> and is no zero-length item, as G is.
      *> A compiler that uses the maximum length in the first case
      *> has no overflow at A and E, and prints 5 in place of 2 and 0
      *> and more than 111 at G; one that
      *> uses the current length for the receiver H stores 3A only
      *> and does not print 3ABC. No element above the count is
      *> read, for its content is undefined (GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02ODK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  T PIC X(8).
       01  L PIC Z9.
       01  G.
           05  E PIC X OCCURS 0 TO 5 DEPENDING ON N.
       01  K.
           05  KX PIC X VALUE "K".
           05  KE PIC X OCCURS 0 TO 5 DEPENDING ON N.
       01  H.
           05  HN PIC 9.
           05  HE PIC X OCCURS 1 TO 5 DEPENDING ON HN.
       01  GN GROUP-USAGE NATIONAL.
           05  EN PIC N OCCURS 1 TO 5 DEPENDING ON N.
       01  GB GROUP-USAGE BIT.
           05  EB PIC 1 OCCURS 0 TO 8 DEPENDING ON N.
       01  ST TYPEDEF STRONG.
           05  SN PIC 9.
           05  SE PIC X OCCURS 1 TO 5 DEPENDING ON SN.
       01  GS TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "-----" TO G
           MOVE 2 TO N
           MOVE "ABCDE" TO G
           DISPLAY "A [" G "]"
           STRING "xyz" DELIMITED BY SIZE INTO G
               ON OVERFLOW
                   DISPLAY "A OVERFLOW [" G "]"
           END-STRING
           MOVE "ABCDE" TO G
           MOVE G TO T
           MOVE FUNCTION LENGTH (G) TO L
           DISPLAY "B [" T "]" L
           MOVE 0 TO N
           MOVE G TO T
           MOVE FUNCTION LENGTH (G) TO L
           DISPLAY "C [" T "]" L
           MOVE K TO T
           MOVE FUNCTION LENGTH (K) TO L
           DISPLAY "K [" T "]" L
           MOVE 1 TO HN
           MOVE "3ABCDE" TO H
           DISPLAY "D [" H "]"
           MOVE 5 TO N
           MOVE N"-----" TO GN
           MOVE 2 TO N
           MOVE N"ABCDE" TO GN
           STRING N"xyz" DELIMITED BY SIZE INTO GN
               ON OVERFLOW
                   IF GN = N"xy"
                       DISPLAY "E NATIONAL RECEIVER"
                   END-IF
           END-STRING
           MOVE 3 TO N
           MOVE FUNCTION LENGTH (GN) TO L
           DISPLAY "F" L
           MOVE 8 TO N
           MOVE B"00000000" TO GB
           MOVE 3 TO N
           MOVE B"11111111" TO GB
           MOVE GB TO T
           DISPLAY "G [" T "]"
           MOVE FUNCTION LENGTH (GB) TO L
           DISPLAY "H" L
           MOVE 2 TO SN OF GS
           MOVE FUNCTION LENGTH (GS) TO L
           DISPLAY "I" L
           MOVE 4 TO SN OF GS
           MOVE FUNCTION LENGTH (GS) TO L
           DISPLAY "J" L
           STOP RUN.
