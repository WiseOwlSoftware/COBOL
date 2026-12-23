      *>--- conformance-case
      *> id: 2002-GR-14_8_30_3-1
      *> rules: [2002-GR-14.8.30.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.3 GR1: "A RELEASE statement may be executed
      *> only when it is within the range of an input procedure being
      *> executed by a SORT statement that references the file-name
      *> associated with record-name-1. If it is executed at any
      *> other time, the EC-FLOW-RELEASE exception condition is set
      *> to exist." The input procedure releases two records of its
      *> own file, and they come back. A RELEASE outside any SORT
      *> then raises the exception, and its declarative ends the run
      *> unit.
           >>TURN EC-FLOW-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELFLOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "relflow.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RELEASE.
       H-P.
           DISPLAY "EC-FLOW-RELEASE RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "SORT ENDED"
           MOVE "ZZZ" TO SF-R
           RELEASE SF-R
           DISPLAY "RELEASE ACCEPTED"
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "BBB" TO SF-R
           RELEASE SF-R
           MOVE "AAA" TO SF-R
           RELEASE SF-R.
       OUT-P SECTION.
       OUT-1.
           PERFORM UNTIL EOF = "Y"
               RETURN SF AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY SF-R
               END-RETURN
           END-PERFORM.
