      *>--- conformance-case
      *> id: merge_sequence_is_checked_in_the_named_alphabet
      *> rules: [2002-GR-14.8.23.3-6, 2014-GR-14.9.23.3-6,
      *>    GR-14.9.24.4-6, 2002-GR-14.5.12.1.5-T14.112,
      *>    2014-GR-14.6.12.1.5-T14.123, GR-14.6.13.1.6-T13.148]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR6: if the records of the USING files "are not
      *> ordered as described in the ASCENDING or DESCENDING KEY clauses
      *> and the collating sequence associated with the MERGE statement,
      *> the EC-SORT-MERGE-SEQUENCE exception condition is set to
      *> exist". The sequence of both statements is REV: C, B, A.
      *> 1: IN1 has C, A and IN2 has B, both in the order of REV. The
      *> result is C B A and no condition exists, although C, A is not
      *> the order of STANDARD-1.
      *> 2: IN1 has B, B and IN2 has A. Equal keys are ordered as an
      *> ASCENDING KEY clause describes, so the result is B B A and no
      *> condition exists. A check that asks for a greater key fails.
      *> 3: IN1 has A, C, which is the order of STANDARD-1 and not of
      *> REV. The USE procedure displays the name of the condition and
      *> stops the run unit.
       >>TURN EC-SORT-MERGE-SEQUENCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgseq1.dat".
           SELECT IN2 ASSIGN TO "mrgseq2.dat".
           SELECT OUT1 ASSIGN TO "mrgseq3.dat".
           SELECT SW ASSIGN TO "mrgseq.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X.
       FD  IN2.
       01  IN2-R PIC X.
       FD  OUT1.
       01  OUT1-R PIC X.
       SD  SW.
       01  SW-R PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2
           MOVE "C" TO IN1-R
           WRITE IN1-R
           MOVE "A" TO IN1-R
           WRITE IN1-R
           MOVE "B" TO IN2-R
           WRITE IN2-R
           CLOSE IN1 IN2
           DISPLAY "1"
           PERFORM MERGE-THEM
           PERFORM SHOW-RESULT
           OPEN OUTPUT IN1 IN2
           MOVE "B" TO IN1-R
           WRITE IN1-R
           MOVE "B" TO IN1-R
           WRITE IN1-R
           MOVE "A" TO IN2-R
           WRITE IN2-R
           CLOSE IN1 IN2
           DISPLAY "2"
           PERFORM MERGE-THEM
           PERFORM SHOW-RESULT
           OPEN OUTPUT IN1
           MOVE "A" TO IN1-R
           WRITE IN1-R
           MOVE "C" TO IN1-R
           WRITE IN1-R
           CLOSE IN1
           DISPLAY "3"
           PERFORM MERGE-THEM
           DISPLAY "NO CONDITION"
           STOP RUN.
       SHOW-RESULT.
           MOVE "N" TO EOF-SW
           OPEN INPUT OUT1
           PERFORM UNTIL EOF-SW = "Y"
               READ OUT1
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY OUT1-R
               END-READ
           END-PERFORM
           CLOSE OUT1.
       MERGE-THEM.
           MERGE SW ON ASCENDING KEY SW-R
               COLLATING SEQUENCE IS REV
               USING IN1 IN2 GIVING OUT1.
