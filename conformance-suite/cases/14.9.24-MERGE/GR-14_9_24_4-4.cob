      *>--- conformance-case
      *> id: GR-14_9_24_4-4
      *> rules: [GR-14.9.24.4-4, 2014-GR-14.9.23.3-1, 2014-GR-14.9.23.3-4,
      *>    GR-14.9.24.4-1, 2002-GR-14.8.23.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR4: records with equal keys are returned in an order
      *> that "a) Follows the order of the associated input files as
      *> specified in the MERGE statement. b) Is such that all records
      *> associated with one input file are returned prior to the return of
      *> records from another input file." The statement names F2 first.
      *> Fails if the files are taken in another order (A1X first), or if the
      *> records of one file stand on both sides of another's (A1X A2X A1Y).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MRGF1.DAT".
           SELECT F2 ASSIGN TO "MRGF2.DAT".
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       SD SW.
       01 SR.
          05 SK PIC X.
          05 SDAT PIC XX.
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A1X" TO R1
           WRITE R1
           MOVE "A1Y" TO R1
           WRITE R1
           MOVE "B1Z" TO R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "A2X" TO R2
           WRITE R2
           MOVE "B2Y" TO R2
           WRITE R2
           CLOSE F2
           MERGE SW ON ASCENDING KEY SK
               USING F2 F1
               OUTPUT PROCEDURE IS SHOW-IT
           STOP RUN.
       SHOW-IT.
           PERFORM UNTIL EOF-FLAG = "Y"
              RETURN SW
                 AT END MOVE "Y" TO EOF-FLAG
                 NOT AT END DISPLAY SR
              END-RETURN
           END-PERFORM.
