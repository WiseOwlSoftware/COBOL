      *>--- conformance-case
      *> id: r85-call-using-a-communication-record
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: "Each of the operands in the USING phrase
      *> must have been defined as a data item in the File Section,
      *> Working-Storage Section, Communication Section, or Linkage
      *> Section".
      *> The operand is the level 01 record that follows a communication
      *> description entry. The program executes no statement of the
      *> message control system. Fails if the record is refused, or if
      *> the called program does not refer to the area of the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECUC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           STATUS KEY IS IN-STAT.
       01  CIN-REC PIC X(87).
       PROCEDURE DIVISION.
       P1.
           MOVE SPACES TO CIN-REC.
           MOVE "QUEUE-A" TO IN-Q.
           CALL "R7ECUCS" USING CIN-REC.
           DISPLAY "QUEUE  " IN-Q.
           DISPLAY "STATUS " IN-STAT.
           STOP RUN.
       END PROGRAM R7ECUC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ECUCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L.
           05  L-Q PIC X(12).
           05  FILLER PIC X(67).
           05  L-STAT PIC X(2).
           05  FILLER PIC X(6).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "GIVEN  " L-Q.
           MOVE "QUEUE-B" TO L-Q.
           MOVE "ZZ" TO L-STAT.
       P2.
           EXIT PROGRAM.
       END PROGRAM R7ECUCS.
