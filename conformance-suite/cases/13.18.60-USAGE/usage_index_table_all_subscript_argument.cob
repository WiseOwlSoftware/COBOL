      *>--- conformance-case
      *> id: usage_index_table_all_subscript_argument
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10, 2002-SR-13.16.58.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR10 names "an intrinsic function argument": a
      *> table of index data items is the argument TE (ALL) of ORD-MAX. The
      *> elements hold the occurrence numbers 1, 3 and 2, so the second is
      *> the largest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XAL3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE USAGE INDEX OCCURS 3 INDEXED BY J.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET J TO 1
           SET TE (1) TO J
           SET J TO 3
           SET TE (2) TO J
           SET J TO 2
           SET TE (3) TO J
           COMPUTE N = FUNCTION ORD-MAX (TE (ALL))
           IF N = 2
               DISPLAY "SECOND"
           END-IF
           STOP RUN.
