      *>--- conformance-case
      *> id: send-from-any-length-item
      *> rules: [SR-14.9.38.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-from-any-length-item-control
      *> source-format: fixed
      *> requires: [A.3-4]
      *>---
      *> §2023:14.9.38.3 SR3. The data description entry of identifier-1
      *> of the marked SEND statement has the ANY LENGTH clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SNDANYI" USING A
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDANYI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       LINKAGE SECTION.
       01  REC PIC X ANY LENGTH.
       PROCEDURE DIVISION USING REC.
       MAIN-Q.
           IF W = 2
<<             SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           GOBACK.
       END PROGRAM SNDANYI.
       END PROGRAM SNDANY.
