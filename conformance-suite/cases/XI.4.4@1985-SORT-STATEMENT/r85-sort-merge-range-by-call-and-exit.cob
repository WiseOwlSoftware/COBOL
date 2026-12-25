      *>--- conformance-case
      *> id: r85-sort-merge-range-by-call-and-exit
      *> rules: [1985-GR-XI.4.4.4-7, 1985-GR-XI.4.4.4-10,
      *>    1985-GR-XI.4.1.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR7, GR10 and §1985:XI.4.1.4 GR8: "The range
      *> includes all statements that are executed as the result of a
      *> transfer of control by CALL, EXIT, GO TO, and PERFORM statements
      *> in the range" of the input or output procedure.
      *> Each of the three procedures performs a range of paragraphs that
      *> ends with an EXIT statement and lies in another section, and in
      *> that range calls a contained program. Control returns from the
      *> EXIT PROGRAM and from the EXIT, and the procedure goes on to its
      *> next record. Fails if a CALL or the end of a performed range
      *> ends the procedure or loses a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ERCE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "R7ERCES".
           SELECT F1 ASSIGN TO "R7ERCEA".
           SELECT F2 ASSIGN TO "R7ERCEB".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05  S-K PIC X(2).
       FD  F1.
       01  F1-R PIC X(2).
       FD  F2.
       01  F2-R PIC X(2).
       WORKING-STORAGE SECTION.
       01  AT-END PIC X.
       01  TAG    PIC X(8).
       01  KY     PIC X(2).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           MOVE "N" TO AT-END.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           OPEN OUTPUT F1 F2.
           MOVE "D4" TO F1-R.
           WRITE F1-R.
           MOVE "C3" TO F2-R.
           WRITE F2-R.
           CLOSE F1 F2.
           MOVE "N" TO AT-END.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS MERGED-S.
           DISPLAY "END".
           STOP RUN.
       IN-S SECTION.
       P1.
           MOVE "B2" TO KY.
           PERFORM GIVE-1 THRU GIVE-X.
           MOVE "--" TO KY.
           PERFORM GIVE-1 THRU GIVE-X.
           MOVE "A1" TO KY.
           PERFORM GIVE-1 THRU GIVE-X.
       OUT-S SECTION.
       P1.
           MOVE "SORTED" TO TAG.
           PERFORM TAKE-1 THRU TAKE-X UNTIL AT-END = "Y".
       MERGED-S SECTION.
       P1.
           MOVE "MERGED" TO TAG.
           PERFORM TAKE-1 THRU TAKE-X UNTIL AT-END = "Y".
       HELP-S SECTION.
       GIVE-1.
           IF KY = "--"
               GO TO GIVE-X.
           MOVE "RELEASED" TO TAG.
           CALL "R7ERCEP" USING TAG KY.
           MOVE KY TO S-K.
           RELEASE S-R.
       GIVE-X.
           EXIT.
       TAKE-1.
           RETURN SF AT END
               MOVE "Y" TO AT-END
               GO TO TAKE-X.
           MOVE S-K TO KY.
           CALL "R7ERCEP" USING TAG KY.
       TAKE-X.
           EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ERCEP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-TAG PIC X(8).
       01  L-KEY PIC X(2).
       PROCEDURE DIVISION USING L-TAG L-KEY.
       P1.
           DISPLAY L-TAG " " L-KEY.
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ERCEP.
       END PROGRAM R7ERCE.
