      *>--- conformance-case
      *> id: SR-14_9_24_3-9
      *> rules: [SR-14.9.24.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR9: "File-name-2, file-name-3, and file-name-4
      *> shall be described in a file description entry that is not for a
      *> report file and is not a sort-merge file description entry." The
      *> three files have FD entries without a REPORT clause.
      *> Fails if the compiler refuses one of the three, or if the merged
      *> records do not reach file-name-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT".
           SELECT IN2 ASSIGN TO "MRGIN2.DAT".
           SELECT OUT1 ASSIGN TO "MRGOUT.DAT".
           SELECT SW1 ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       FD  OUT1.
       01  OUT1-REC PIC X(3).
       SD  SW1.
       01  SW1-REC.
           05 SW1-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A01" TO IN1-REC
           WRITE IN1-REC
           MOVE "C03" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B02" TO IN2-REC
           WRITE IN2-REC
           MOVE "D04" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW1 ON ASCENDING KEY SW1-KEY
               USING IN1 IN2
               GIVING OUT1
           OPEN INPUT OUT1
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT1-REC
               END-READ
           END-PERFORM
           CLOSE OUT1
           STOP RUN.
