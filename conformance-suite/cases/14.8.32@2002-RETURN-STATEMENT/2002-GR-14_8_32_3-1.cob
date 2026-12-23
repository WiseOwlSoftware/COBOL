      *>--- conformance-case
      *> id: 2002-GR-14_8_32_3-1
      *> rules: [2002-GR-14.8.32.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.3 GR1: "A RETURN statement may be executed
      *> only when it is within the range of an output procedure
      *> being executed by a MERGE or SORT statement that references
      *> file-name. If it is executed at any other time, the
      *> EC-FLOW-RETURN exception condition is set to exist." The
      *> output procedure's RETURN gives the record; a RETURN after
      *> the SORT raises the exception, and its declarative ends the
      *> run unit.
           >>TURN EC-FLOW-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETFLOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "retflow.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-R PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN.
       H-P.
           DISPLAY "EC-FLOW-RETURN RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "SORT ENDED"
           RETURN SF
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-RETURN
           DISPLAY "RETURN ACCEPTED"
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "AAA" TO SF-R
           RELEASE SF-R.
       OUT-P SECTION.
       OUT-1.
           RETURN SF AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY SF-R
           END-RETURN.
