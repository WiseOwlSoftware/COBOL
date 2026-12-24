      *>--- conformance-case
      *> id: SR-14_9_24_3-2
      *> rules: [SR-14.9.24.3-2, 2014-SR-14.9.23.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR2: "File-name-1 shall be described in a sort-merge
      *> file description entry in the data division." SW has an SD entry.
      *> Fails if the compiler refuses the MERGE of a file described by an SD
      *> entry, or loses or misplaces one of the four records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MRGF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "MRGF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       FD  F2.
       01  F2-REC PIC X(3).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A01" TO F1-REC
           WRITE F1-REC
           MOVE "C03" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "B02" TO F2-REC
           WRITE F2-REC
           MOVE "D04" TO F2-REC
           WRITE F2-REC
           CLOSE F2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-SEC
           STOP RUN.
       OUT-SEC SECTION.
       OUT-PARA.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SW-REC
               END-RETURN
           END-PERFORM.
