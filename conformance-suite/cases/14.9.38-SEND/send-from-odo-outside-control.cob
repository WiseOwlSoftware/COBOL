      *>--- conformance-case
      *> id: send-from-odo-outside-control
      *> rules: [SR-14.9.38.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-from-odo-outside: identifier-1 and its
      *> subordinates have no an OCCURS DEPENDING ON whose object lies
      *> outside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  CNT PIC 9 VALUE 3.
       01  REC.
           05  R1 PIC XX.
           05  R2 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
