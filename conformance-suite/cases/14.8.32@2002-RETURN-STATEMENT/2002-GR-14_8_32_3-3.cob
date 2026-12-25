      *>--- conformance-case
      *> id: 2002-GR-14_8_32_3-3
      *> rules: [2002-GR-14.8.32.3-3, 2014-GR-14.9.32.3-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.32.3 GR3: the RETURN makes available "the next
      *> existing record in the file referenced by file-name-1, as
      *> determined by the keys listed in the SORT or MERGE
      *> statement"; "If no next logical record exists in the file
      *> referenced by file-name-1, the at end condition is set to
      *> exist and control is transferred to imperative-statement-1
      *> of the AT END phrase", then "to the end of the RETURN
      *> statement and the NOT AT END phrase is ignored". "After the
      *> execution of imperative-statement-1 in the AT END phrase, no
      *> RETURN statement may be executed as part of the current
      *> output procedure. If such a RETURN statement is executed,
      *> the EC-SORT-MERGE-RETURN exception condition is set to
      *> exist". The keys 1, 2, 3 come back downward, the fourth
      *> RETURN is at end, the fifth raises the exception, and its
      *> declarative ends the run unit.
           >>TURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETNEXT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "retnext.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-R.
          05 SF-K PIC 9.
          05 SF-D PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RETURN.
       H-P.
           DISPLAY "EC-SORT-MERGE-RETURN RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SF ON DESCENDING KEY SF-K
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "SORT ENDED"
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE 2 TO SF-K
           MOVE "TWO" TO SF-D
           RELEASE SF-R
           MOVE 3 TO SF-K
           MOVE "THREE" TO SF-D
           RELEASE SF-R
           MOVE 1 TO SF-K
           MOVE "ONE" TO SF-D
           RELEASE SF-R.
       OUT-P SECTION.
       OUT-1.
           PERFORM 4 TIMES
               RETURN SF
                   AT END DISPLAY "AT END"
                   NOT AT END DISPLAY SF-D
               END-RETURN
               DISPLAY "NEXT STATEMENT"
           END-PERFORM
           RETURN SF
               AT END DISPLAY "SECOND AT END"
               NOT AT END DISPLAY "SECOND NOT AT END"
           END-RETURN
           DISPLAY "FIFTH RETURN ACCEPTED".
