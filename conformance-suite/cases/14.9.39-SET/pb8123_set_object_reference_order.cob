      *>--- conformance-case
      *> id: pb8123_set_object_reference_order
      *> rules: [GR-14.9.39.4-9, GR-14.6.4-7, 2002-GR-14.8.35.3-8,
      *>    2002-GR-14.5.4-7, 2014-GR-14.9.35.3-9, 2014-GR-14.6.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8123. ISO 14.9.39.4 GR9 (2002 14.8.35.3 GR8, 2014
      *> 14.9.35.3 GR9) places the reference in each identifier-3 in
      *> the order specified and says nothing of item identification,
      *> unlike GR2 and GR12, so 14.6.4 (2002 14.5.4) applies: the
      *> identifiers are evaluated as the first operation of the
      *> statement. f(O(1)) is taken before O(1) is stored: 2 while
      *> it is NULL, 3 while it is set.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8123OC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB8123OC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8123ON.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8123OC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE PB8123OC.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-O RETURNING L-N.
           IF L-O = NULL MOVE 2 TO L-N ELSE MOVE 3 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8123ON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8123OR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8123OC
           FUNCTION PB8123ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT TYPEDEF STRONG.
          05 O USAGE OBJECT REFERENCE PB8123OC OCCURS 3.
       01 G TYPE GT.
       01 Q USAGE OBJECT REFERENCE PB8123OC.
       01 I PIC 9.
       PROCEDURE DIVISION.
           INVOKE PB8123OC "NEW" RETURNING Q
           SET O(1) O(2) O(3) TO NULL
           SET O(1) O(PB8123ON(O(1))) TO Q
           DISPLAY "SET  " WITH NO ADVANCING
           PERFORM SHOW-ALL
           SET O(1) O(2) O(3) TO Q
           SET O(1) O(PB8123ON(O(1))) TO NULL
           DISPLAY "NULL " WITH NO ADVANCING
           PERFORM SHOW-ALL
           STOP RUN.
       SHOW-ALL.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF O(I) = NULL
                   DISPLAY "-" WITH NO ADVANCING
               ELSE
                   DISPLAY "O" WITH NO ADVANCING
               END-IF
           END-PERFORM
           DISPLAY " ".
       END PROGRAM PB8123OR.
