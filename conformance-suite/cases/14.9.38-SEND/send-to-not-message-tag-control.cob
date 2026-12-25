      *>--- conformance-case
      *> id: send-to-not-message-tag-control
      *> rules: [SR-14.9.38.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-to-not-message-tag: data-name-1 is a message-
      *> tag data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNTAG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC PIC X(8).
       01  T PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND TO MT FROM REC
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
