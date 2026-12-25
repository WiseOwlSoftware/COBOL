      *>--- conformance-case
      *> id: pb8120_set_program_pointer_order
      *> rules: [GR-14.9.39.4-16, 2002-GR-14.8.35.3-13,
      *>    2014-GR-14.9.35.3-16, FMT-14.9.39.2, GR-14.9.39.1-p1,
      *>    2002-FMT-14.8.35.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8120. ISO 14.9.39.4 GR16 (2002 14.8.35.3 GR13,
      *> 2014 14.9.35.3 GR16): "Item identification of the data item
      *> referenced by identifier-7 is done immediately before the
      *> value of that data item is changed". The second receiver is
      *> P(f(P(1))): f gives 3 when P(1) is set and 2 when it is
      *> NULL, after the store in P(1). So P(1) and P(3) are set, and
      *> TO NULL changes P(1) and P(2).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120QN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE PROGRAM-POINTER.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8120QN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120QO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8120QN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q USAGE PROGRAM-POINTER.
       01 GT TYPEDEF STRONG.
          05 P USAGE PROGRAM-POINTER OCCURS 3.
       01 G TYPE GT.
       01 I PIC 9.
       PROCEDURE DIVISION.
           PERFORM CLEAR-ALL
           SET Q TO ADDRESS OF PROGRAM "PB8120QA"
           SET P(1) P(PB8120QN(P(1))) TO Q
           DISPLAY "ITEM " WITH NO ADVANCING
           PERFORM SHOW-ALL
           PERFORM CLEAR-ALL
           SET P(1) P(PB8120QN(P(1))) TO ADDRESS OF PROGRAM "PB8120QA"
           DISPLAY "ADDR " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET P(1) P(2) P(3) TO Q
           SET P(1) P(PB8120QN(P(1))) TO NULL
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
                   CALL P(I)
               END-IF
           END-PERFORM
           DISPLAY " ".
       END PROGRAM PB8120QO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120QA.
       PROCEDURE DIVISION.
           DISPLAY "A" WITH NO ADVANCING
           GOBACK.
       END PROGRAM PB8120QA.
