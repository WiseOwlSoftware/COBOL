      *>--- conformance-case
      *> id: pb8120_set_pointer_order
      *> rules: [GR-14.9.39.4-12, GR-14.9.39.4-20,
      *>    2002-GR-14.8.35.3-11, 2002-GR-14.8.35.3-17,
      *>    2014-GR-14.9.35.3-12, 2014-GR-14.9.35.3-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8120. ISO 14.9.39.4 GR12 (2002 14.8.35.3 GR11,
      *> 2014 14.9.35.3 GR12): "Item identification of the data item
      *> referenced by identifier-5 is done immediately before the
      *> value of that data item is changed"; GR20 (2002 GR17, 2014
      *> GR20) says the same of identifier-9. The second receiver is
      *> P(f(P(1))): f gives 3 once the statement has changed P(1)
      *> and 2 before. ITEM, ADDR: P(1) and P(3) address X. NULL: f
      *> gives 2 after P(1) is NULL, so P(3) keeps its address. UP:
      *> P(1) and P(3) address the second character, P(2) the first.
      *> DOWN: P(1) equals Q after its own store, so f gives 2 and
      *> P(3) keeps the third character.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120PN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8120PN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120PA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-Q USAGE POINTER.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P L-Q RETURNING L-N.
           IF L-P = L-Q MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8120PA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120PO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8120PN
           FUNCTION PB8120PA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "WXYZ".
       01 B PIC X BASED.
       01 Q USAGE POINTER.
       01 GT TYPEDEF STRONG.
          05 P USAGE POINTER OCCURS 3.
       01 G TYPE GT.
       01 I PIC 9.
       PROCEDURE DIVISION.
           PERFORM CLEAR-ALL
           SET Q TO ADDRESS OF X
           SET P(1) P(PB8120PN(P(1))) TO Q
           DISPLAY "ITEM " WITH NO ADVANCING
           PERFORM SHOW-ALL
           PERFORM CLEAR-ALL
           SET P(1) P(PB8120PN(P(1))) TO ADDRESS OF X
           DISPLAY "ADDR " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET P(1) P(2) P(3) TO Q
           SET P(1) P(PB8120PN(P(1))) TO NULL
           DISPLAY "NULL " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET P(1) P(2) P(3) TO Q
           SET P(1) P(PB8120PA(P(1) Q)) UP BY 1
           DISPLAY "UP   " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET P(1) P(2) P(3) TO ADDRESS OF X(3:1)
           SET Q TO ADDRESS OF X(2:1)
           SET P(1) P(PB8120PA(P(1) Q)) DOWN BY 1
           DISPLAY "DOWN " WITH NO ADVANCING
           PERFORM SHOW-ALL
           STOP RUN.
       CLEAR-ALL.
           SET P(1) P(2) P(3) TO NULL.
       SHOW-ALL.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF P(I) = NULL
                   DISPLAY "-" WITH NO ADVANCING
               ELSE
                   SET ADDRESS OF B TO P(I)
                   DISPLAY B WITH NO ADVANCING
               END-IF
           END-PERFORM
           DISPLAY " ".
       END PROGRAM PB8120PO.
