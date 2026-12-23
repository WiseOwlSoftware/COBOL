      *>--- conformance-case
      *> id: pb8121_free_order
      *> rules: [GR-14.9.15.4-2, 2002-GR-14.8.14.3-2,
      *>    2014-GR-14.9.14.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.15.4 GR2 (2002 14.8.14.3 GR2, 2014
      *> 14.9.14.3 GR2): several data-name-1 give the results of a
      *> separate FREE statement for each, in the order specified.
      *> The first sets P(1) to NULL, so f(P(1)) is 2 when the second
      *> operand is identified: P(2) is released and P(3) keeps its
      *> address.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8121PN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8121PN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121FR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8121PN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X BASED.
       01 GT TYPEDEF STRONG.
          05 P USAGE POINTER OCCURS 3.
       01 G TYPE GT.
       01 I PIC 9.
       PROCEDURE DIVISION.
           ALLOCATE B RETURNING P(1)
           ALLOCATE B RETURNING P(2)
           ALLOCATE B RETURNING P(3)
           FREE P(1) P(PB8121PN(P(1)))
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF P(I) = NULL
                   DISPLAY "P" I " NULL"
               ELSE
                   DISPLAY "P" I " SET"
               END-IF
           END-PERFORM
           STOP RUN.
       END PROGRAM PB8121FR.
