      *>--- conformance-case
      *> id: GR-14_9_24_4-3
      *> rules: [GR-14.9.24.4-3, GR-14.9.24.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR3: the key data items are listed "in order of
      *> decreasing significance without regard to how they are divided into
      *> KEY phrases", ASCENDING orders from the lowest value and DESCENDING
      *> from the highest, and the words "are transitive across all
      *> occurrences of data-name-1 until another occurrence of the word
      *> ASCENDING or DESCENDING is encountered."
      *> MK1 is ascending; MK2 and MK3 are descending, MK3 by transitivity.
      *> GR1: "The MERGE statement merges all records contained on the files
      *> referenced by file-name-2 and file-name-3."
      *> Fails if MK3 is taken as ascending, if MK2 and MK3 change places
      *> (A1S would come first), if a phrase's direction is lost, or if one
      *> of the six records is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MF ASSIGN TO "MRGWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD MF.
       01 MF-REC.
          05 MK1 PIC X.
          05 MK2 PIC 9.
          05 MK3 PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A3Q" TO IN1-REC
           WRITE IN1-REC
           MOVE "A1M" TO IN1-REC
           WRITE IN1-REC
           MOVE "B2K" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "A3R" TO IN2-REC
           WRITE IN2-REC
           MOVE "A1S" TO IN2-REC
           WRITE IN2-REC
           MOVE "B2L" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MF ON ASCENDING KEY MK1
                    ON DESCENDING KEY MK2 MK3
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN MF
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY MF-REC
              END-RETURN
           END-PERFORM.
