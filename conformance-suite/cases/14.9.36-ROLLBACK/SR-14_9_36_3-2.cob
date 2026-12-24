      *>--- conformance-case
      *> id: SR-14_9_36_3-2
      *> rules: [SR-14.9.36.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.36.3 SR2: "This statement shall not be specified in the
      *> input or output procedure of a MERGE or SORT statement." After the
      *> SORT statement it is no part of either procedure and is allowed.
      *> Fails if the compiler refuses it there, or if the run does not go on
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SREC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           ROLLBACK
           DISPLAY "AFTER ROLLBACK"
           STOP RUN.
       IN-PROC.
           MOVE "CCC" TO SREC
           RELEASE SREC
           MOVE "AAA" TO SREC
           RELEASE SREC
           MOVE "BBB" TO SREC
           RELEASE SREC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SFILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SREC
               END-RETURN
           END-PERFORM.
