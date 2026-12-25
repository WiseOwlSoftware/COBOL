      *>--- conformance-case
      *> id: GR-8_6_5-p3
      *> rules: [GR-8.6.5-p3, 2014-GR-8.6.4-p3, 2002-GR-8.6.4-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.5 (GR-8.6.5-p3): "The association ends: — when its
      *> implicit data-address pointer is set to a different value, —
      *> when the ..."
      *> The association of a linkage based item ends with the
      *> runtime element: the second call prints UNASSOCIATED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKBM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           CALL "LKBS" USING W
           CALL "LKBS" USING W
           STOP RUN.
       END PROGRAM LKBM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKBS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       01  B PIC X(4) BASED.
       PROCEDURE DIVISION USING P.
           IF ADDRESS OF B = NULL
               DISPLAY "UNASSOCIATED"
           ELSE
               DISPLAY "ASSOCIATED " B
           END-IF
           SET ADDRESS OF B TO ADDRESS OF P
           DISPLAY B
           GOBACK.
       END PROGRAM LKBS.
