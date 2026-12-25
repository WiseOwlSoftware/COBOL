      *>--- conformance-case
      *> id: pb5276-sort-giving-same-record-area-85-control
      *> rules: [1985-SR-XI.4.4.3-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5276-sort-giving-same-record-area-85: the same
      *> program without the SAME RECORD AREA clause. Both GIVING files
      *> are written; the second is read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5276RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P5276I1".
           SELECT IN2 ASSIGN TO "P5276I2".
           SELECT OUT1 ASSIGN TO "P5276O1".
           SELECT OUT2 ASSIGN TO "P5276O2".
           SELECT SW ASSIGN TO "P5276SW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       FD  OUT1.
       01  OUT1-REC PIC X(4).
       FD  OUT2.
       01  OUT2-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1 IN2.
           MOVE "CCCC" TO IN1-REC. WRITE IN1-REC.
           MOVE "AAAA" TO IN1-REC. WRITE IN1-REC.
           MOVE "BBBB" TO IN2-REC. WRITE IN2-REC.
           CLOSE IN1 IN2.
           SORT SW ON ASCENDING KEY SK USING IN1 IN2 GIVING OUT1 OUT2.
           OPEN INPUT OUT2.
           PERFORM UNTIL EOF1 = "Y"
              READ OUT2 AT END MOVE "Y" TO EOF1
                 NOT AT END DISPLAY OUT2-REC END-READ
           END-PERFORM.
           CLOSE OUT2.
           STOP RUN.
