      *>--- conformance-case
      *> id: suite14_delete_after_rewrite_and_start
      *> rules: [2002-GR-14.8.9.3-2, 2014-GR-14.9.9.3-2,
      *>    GR-14.9.10.4-2, 2002-GR-9.1.12-p1, 2014-GR-9.1.12-p1,
      *>    2002-GR-9.1.12.6-3, 2014-GR-9.1.12.6-3, GR-9.1.13.7-3]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.9.3 GR2 (§2002:14.8.9.3 GR2, §2023:14.9.10.4 GR2):
      *> "the last input-output statement executed for file-name-1
      *> prior to the execution of the DELETE statement shall have been
      *> a successfully executed READ statement."
      *> A READ has succeeded before each DELETE below, but in legs 1,
      *> 2 and 4 another statement stands between them: a REWRITE, a
      *> START, the DELETE of leg 3. Those three are unsuccessful (I-O
      *> status 43, §2014:9.1.12.6) and remove nothing; leg 3 removes
      *> A003. A compiler that remembers only that a record was read
      *> deletes A001 or A002.
      *> The declarative takes each critical status and resumes, so no
      *> line depends on what the implementor does after one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W867E3FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "w14del.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR.
           02  XK PIC X(4).
           02  XV PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LEG PIC X VALUE "0".
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       X-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON X.
       X-ERR-P.
           DISPLAY "LEG " LEG " STATUS " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT X
           MOVE "A001one" TO XR
           WRITE XR
           MOVE "A002two" TO XR
           WRITE XR
           MOVE "A003six" TO XR
           WRITE XR
           CLOSE X
           OPEN I-O X
           MOVE "1" TO LEG
           READ X
           MOVE "new" TO XV
           REWRITE XR
           DELETE X RECORD
           MOVE "2" TO LEG
           READ X
           MOVE "A003" TO XK
           START X KEY IS EQUAL TO XK
           DELETE X RECORD
           MOVE "3" TO LEG
           READ X
           DELETE X RECORD
           DISPLAY "LEG 3 STATUS " FS
           MOVE "4" TO LEG
           DELETE X RECORD
           CLOSE X
           OPEN INPUT X
           PERFORM UNTIL AT-END = "Y"
               READ X AT END MOVE "Y" TO AT-END
                   NOT AT END DISPLAY XR
               END-READ
           END-PERFORM
           CLOSE X
           STOP RUN.
