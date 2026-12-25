      *>--- conformance-case
      *> id: pb7684_release_global_sort_record_outside_sort
      *> rules: [GR-14.9.32.4-1, 2014-GR-14.9.30.3-1,
      *>    GR-14.6.13.1.6-T13.36, 2002-GR-14.5.12.1.5-T14.20,
      *>    2014-GR-14.6.12.1.5-T14.25, 2002-GR-14.8.30.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7684 - the RELEASE of a containing program's GLOBAL
      *> sort record in a contained program, executed when no SORT is.
      *> §2002:14.8.30.3 GR1 (§2023:14.9.32.4 GR1): "A RELEASE statement
      *> may be executed only when it is within the range of an input
      *> procedure being executed by a SORT statement that references
      *> the file-name associated with record-name-1. If it is executed
      *> at any other time, the EC-FLOW-RELEASE exception condition is
      *> set to exist." The statement is legal source; the first CALL,
      *> before the SORT, raises the exception, which the contained
      *> program's declarative handles, and the second, from the input
      *> procedure, releases the record. Fails if the first raises
      *> nothing, if its record is among the sorted ones, or if the
      *> second raises.
       >>TURN EC-FLOW-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7684B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB7684B.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR GLOBAL.
           05 SK PIC X(3).
       WORKING-STORAGE SECTION.
       01  SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           CALL "RGOUT"
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "DONE"
           STOP RUN.
       IN-P.
           MOVE "AAA" TO SK
           CALL "RGOUT".
       OUT-P.
           PERFORM UNTIL SW = "Y"
               RETURN SF AT END MOVE "Y" TO SW
                   NOT AT END DISPLAY SK
               END-RETURN
           END-PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGOUT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RELEASE.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           RELEASE SR
           DISPLAY "AFTER"
           GOBACK.
       END PROGRAM RGOUT.
       END PROGRAM PB7684B.
