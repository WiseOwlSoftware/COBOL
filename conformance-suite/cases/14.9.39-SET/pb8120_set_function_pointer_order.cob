      *>--- conformance-case
      *> id: pb8120_set_function_pointer_order
      *> rules: [GR-14.9.39.4-14, 2014-GR-14.9.35.3-14, FMT-14.9.39.2,
      *>    GR-14.9.39.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB8120. ISO 14.9.39.4 GR14 (2014 14.9.35.3 GR14):
      *> "Item identification of the data item referenced by
      *> identifier-12 is done immediately before the value of that
      *> data item is changed". The second receiver is P(f(P(1))): f
      *> gives 3 when P(1) is set and 2 when it is NULL, after the
      *> store in P(1). So P(1) and P(3) are set, and TO NULL changes
      *> P(1) and P(2).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9.
       PROCEDURE DIVISION RETURNING L-N.
           MOVE 7 TO L-N
           GOBACK.
       END FUNCTION PB8120FA.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8120FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE FUNCTION-POINTER TO PB8120FA.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8120FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120FO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8120FA
           FUNCTION PB8120FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q USAGE FUNCTION-POINTER TO PB8120FA.
       01 GT TYPEDEF STRONG.
          05 P USAGE FUNCTION-POINTER TO PB8120FA OCCURS 3.
       01 G TYPE GT.
       01 I PIC 9.
       PROCEDURE DIVISION.
           PERFORM CLEAR-ALL
           SET Q TO ADDRESS OF FUNCTION PB8120FA
           SET P(1) P(PB8120FN(P(1))) TO Q
           DISPLAY "ITEM " WITH NO ADVANCING
           PERFORM SHOW-ALL
           PERFORM CLEAR-ALL
           SET P(1) P(PB8120FN(P(1))) TO ADDRESS OF FUNCTION PB8120FA
           DISPLAY "ADDR " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET P(1) P(2) P(3) TO Q
           SET P(1) P(PB8120FN(P(1))) TO NULL
           DISPLAY "NULL " WITH NO ADVANCING
           PERFORM SHOW-ALL
           STOP RUN.
       CLEAR-ALL.
           SET P(1) P(2) P(3) TO NULL.
       SHOW-ALL.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF P(I) = NULL
                   DISPLAY "-" WITH NO ADVANCING
               ELSE
                   DISPLAY "F" WITH NO ADVANCING
               END-IF
           END-PERFORM
           DISPLAY " ".
       END PROGRAM PB8120FO.
