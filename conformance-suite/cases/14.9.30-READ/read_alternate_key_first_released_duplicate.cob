      *>--- conformance-case
      *> id: read_alternate_key_first_released_duplicate
      *> rules: [2002-GR-14.8.29.3-29, 2014-GR-14.9.29.3-30,
      *>    GR-14.9.30.4-32, 2002-SR-14.8.29.2-10]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR32 (§2014:14.9.29.3 GR30, §2002:14.8.29.3
      *> GR29): "In the case of an alternate key with duplicate
      *> values, the first record found is the first record in a
      *> sequence of duplicates that was released to the operating
      *> environment", and "If no record is so identified, the
      *> invalid key condition exists".
      *> The three records with the alternate key 5 are written in
      *> the order of the prime keys 6, 8, 3: the random READ gives
      *> 6, which is neither the lowest nor the highest, nor the
      *> last. No record has the alternate key 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDALTFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdaltfr.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK WITH DUPLICATES
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R.
          02 PK PIC X.
          02 AK PIC X.
          02 TX PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "14OTHER" TO F-R
           WRITE F-R
           MOVE "65SIX  " TO F-R
           WRITE F-R
           MOVE "85EIGHT" TO F-R
           WRITE F-R
           MOVE "35THREE" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           MOVE "5" TO AK
           READ F KEY IS AK
               INVALID KEY DISPLAY "INVALID KEY: WRONG"
               NOT INVALID KEY DISPLAY PK " " TX (1:3)
           END-READ
           MOVE "7" TO AK
           READ F KEY IS AK
               INVALID KEY DISPLAY "INVALID KEY " ST
               NOT INVALID KEY DISPLAY PK " " TX ": WRONG"
           END-READ
           CLOSE F
           STOP RUN.
