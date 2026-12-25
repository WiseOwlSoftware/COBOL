      *>--- conformance-case
      *> id: send-returning-not-message-tag-control
      *> rules: [SR-14.9.38.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-returning-not-message-tag: data-name-2 is a
      *> message-tag data item.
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
               SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
