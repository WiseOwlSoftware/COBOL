      *>--- conformance-case
      *> id: delete-not-invalid-key-alone-85
      *> rules: [1985-GR-VIII.4.3.4-8]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.4 GR8: "Transfer of control following the
      *> successful or unsuccessful execution of the DELETE operation
      *> depends on the presence or absence of the optional INVALID KEY
      *> and NOT INVALID KEY phrases in the DELETE statement."
      *> The DELETE of record 1 is successful and has the NOT INVALID
      *> KEY phrase without the INVALID KEY phrase, so control goes to
      *> the statement of the NOT INVALID KEY phrase
      *> (§1985:VIII.1.3.5): DELETED 00. The READ of record 1 is then
      *> an invalid key, 23. A compiler that takes the NOT INVALID KEY
      *> phrase only beside INVALID KEY omits the line DELETED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELNIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELNIK.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "ONE1" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE F.
           OPEN I-O F.
           DELETE F RECORD
               NOT INVALID KEY DISPLAY "DELETED " ST
           END-DELETE.
           READ F
               INVALID KEY DISPLAY "GONE " ST
               NOT INVALID KEY DISPLAY "STILL " F-REC
           END-READ.
           CLOSE F.
           STOP RUN.
