      *>--- conformance-case
      *> id: send-returning-not-message-tag
      *> rules: [SR-14.9.38.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-returning-not-message-tag-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR4. data-name-2 of the marked SEND statement
      *> is not a message-tag data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC PIC X(8).
       01  T PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO "SRV1" FROM REC RETURNING T
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
