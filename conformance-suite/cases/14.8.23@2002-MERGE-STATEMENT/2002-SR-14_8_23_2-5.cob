      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-5
      *> rules: [2002-SR-14.8.23.2-5, 2014-SR-14.9.23.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR5: "Alphabet-name-1 shall reference an
      *> alphabet that defines an alphanumeric collating sequence."
      *> The MERGE names ISO-SEQ, an alphabet defined FOR
      *> ALPHANUMERIC, and that sequence orders its alphanumeric key
      *> (§2002:14.8.23.3 GR5 a): A, B, C. The program collating
      *> sequence orders the same letters the other way, so the order
      *> printed is alphabet-name-1's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV-SEQ.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ FOR ALPHANUMERIC IS "C" "B" "A"
           ALPHABET ISO-SEQ FOR ALPHANUMERIC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X.
       FD  IN2.
       01  IN2-REC PIC X.
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A" TO IN1-REC
           WRITE IN1-REC
           MOVE "C" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               COLLATING SEQUENCE IS ISO-SEQ
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SW-KEY
               END-RETURN
           END-PERFORM.
