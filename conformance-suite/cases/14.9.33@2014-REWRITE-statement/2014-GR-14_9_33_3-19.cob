      *>--- conformance-case
      *> id: 2014-GR-14_9_33_3-19
      *> rules: [2014-GR-14.9.33.3-19]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.33.3 GR19 on files with RECORD VARYING 2 TO 6.
      *> X (indexed, DEPENDING ON): record-name-1 of 1 and of 7
      *> bytes gives 44 and the record stays; 2 and 6 bytes, the
      *> limits themselves, give 00; literal-1 of 7 and 1 bytes, 44.
      *> Y (indexed) and Z (relative) have no DEPENDING ON phrase:
      *> the size of identifier-1 alone decides, 7 and 1 give 44, 2
      *> and 6 give 00. Fails if a limit is taken for outside, if
      *> the range is tested only where DEPENDING ON is written, or
      *> if one organization is not tested.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S3319.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "S3319X.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS FS.
           SELECT Y ASSIGN TO "S3319Y.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS YK FILE STATUS IS FS.
           SELECT Z ASSIGN TO "S3319Z.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD X RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 XR.
          05 XK PIC X.
          05 XD PIC X(5).
       FD Y RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 YR.
          05 YK PIC X.
          05 YD PIC X(5).
       FD Z RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 ZR PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9 VALUE 1.
       01 L PIC 99.
       01 L-E PIC Z9.
       01 W1 PIC X VALUE "A".
       01 W2 PIC XX VALUE "Ab".
       01 W6 PIC X(6) VALUE "Aghijk".
       01 W7 PIC X(7) VALUE "ABCDEFG".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT X Y Z
           MOVE 4 TO L
           MOVE "AEEP" TO XR
           WRITE XR
           MOVE "AEEPPP" TO YR
           WRITE YR
           MOVE "AEEPPP" TO ZR
           WRITE ZR
           CLOSE X Y Z
           OPEN I-O X Y Z
           MOVE "ANEW" TO XR
           MOVE 1 TO L
           REWRITE XR
           DISPLAY "X NAMED 1 " FS
           MOVE "ANEW" TO XR
           MOVE 7 TO L
           REWRITE XR
           DISPLAY "X NAMED 7 " FS
           MOVE 4 TO L
           REWRITE FILE X FROM "ABCDEFG"
           DISPLAY "X LIT 7   " FS
           REWRITE FILE X FROM "A"
           DISPLAY "X LIT 1   " FS
           PERFORM SHOW-X
           MOVE "AZZZZZ" TO XR
           MOVE 2 TO L
           REWRITE XR
           DISPLAY "X NAMED 2 " FS
           PERFORM SHOW-X
           MOVE "AYYYYY" TO XR
           MOVE 6 TO L
           REWRITE XR
           DISPLAY "X NAMED 6 " FS
           PERFORM SHOW-X
           REWRITE FILE Y FROM W7
           DISPLAY "Y 7 " FS
           REWRITE FILE Y FROM W1
           DISPLAY "Y 1 " FS
           REWRITE FILE Y FROM W2
           DISPLAY "Y 2 " FS
           REWRITE FILE Y FROM W6
           DISPLAY "Y 6 " FS
           REWRITE FILE Z FROM W7
           DISPLAY "Z 7 " FS
           REWRITE FILE Z FROM W1
           DISPLAY "Z 1 " FS
           REWRITE FILE Z FROM W2
           DISPLAY "Z 2 " FS
           REWRITE FILE Z FROM W6
           DISPLAY "Z 6 " FS
           CLOSE X Y Z
           STOP RUN.
       SHOW-X.
           MOVE 0 TO L
           MOVE "A" TO XK
           READ X INVALID KEY DISPLAY "X NONE" END-READ
           MOVE L TO L-E
           DISPLAY "X " L-E " [" XR (1:L) "]".
