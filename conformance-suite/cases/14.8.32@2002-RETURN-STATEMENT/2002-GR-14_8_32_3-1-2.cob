      *>--- conformance-case
      *> id: 2002-GR-14_8_32_3-1-2
      *> rules: [2002-GR-14.8.32.3-1, 2002-GR-14.8.32.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.3 GR1: a RETURN is allowed "within the range
      *> of an output procedure being executed by a MERGE or SORT
      *> statement that references file-name. If it is executed at
      *> any other time, the EC-FLOW-RETURN exception condition is
      *> set to exist." In the output procedure of the MERGE it
      *> returns the records; after the MERGE it raises the
      *> condition, and the USE procedure ends the run unit.
      *> GR3: "If a procedure branching or conditional statement that
      *> causes explicit transfer of control is executed, control is
      *> transferred according to the rules for that statement". The
      *> AT END phrase has GO TO OUT-END, so OUT-MORE is not executed
      *> again.
           >>TURN EC-FLOW-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETMERGE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "retmrg1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "retmrg2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "retmrg.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1.
       01 I1-R PIC X(2).
       FD I2.
       01 I2-R PIC X(2).
       SD SW.
       01 SW-R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "BB" TO I1-R
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT I2
           MOVE "AA" TO I2-R
           WRITE I2-R
           CLOSE I2
           MERGE SW ON ASCENDING KEY SW-R
               USING I1 I2
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "MERGE ENDED"
           RETURN SW
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-RETURN
           DISPLAY "RETURN ACCEPTED"
           STOP RUN.
       OUT-S SECTION.
       OUT-MORE.
           RETURN SW
               AT END
                   DISPLAY "AT END"
                   GO TO OUT-END
               NOT AT END
                   DISPLAY SW-R
           END-RETURN
           GO TO OUT-MORE.
       OUT-NEVER.
           DISPLAY "NOT REACHED".
       OUT-END.
           DISPLAY "OUT-END".
