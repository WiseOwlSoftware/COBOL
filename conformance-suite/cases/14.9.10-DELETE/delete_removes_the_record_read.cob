      *>--- conformance-case
      *> id: delete_removes_the_record_read
      *> rules: [GR-14.9.10.4-2, 2014-GR-14.9.9.3-2, 2002-GR-14.8.9.3-2,
      *>    1985-GR-VIII.4.3.4-2, 1985-GR-IX.4.3.4-2]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.4 GR2 (§2014:14.9.9.3 GR2, §2002:14.8.9.3 GR2,
      *> §1985:VIII.4.3.4 GR2, §1985:IX.4.3.4 GR2), sequential access:
      *> the DELETE removes "the record that was accessed by that READ
      *> statement", whatever the relative key data item or the record
      *> key in the record area holds when the DELETE is executed. Each
      *> file has three records; the second is read, the key is set to
      *> the first record's, and the second is the one that is gone.
      *> Why it can fail: a compiler that deletes by the key, as it
      *> does in random access, removes the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELREADR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "delreadr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
               FILE STATUS IS SR.
           SELECT X ASSIGN TO "delreadx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS XK
               FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD  R.
       01  RR PIC X(4).
       FD  X.
       01  XR.
           02  XK PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(3).
       01  SR PIC XX.
       01  SX PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R X.
           MOVE "R001" TO RR.
           WRITE RR INVALID KEY DISPLAY "KEY R".
           MOVE "R002" TO RR.
           WRITE RR INVALID KEY DISPLAY "KEY R".
           MOVE "R003" TO RR.
           WRITE RR INVALID KEY DISPLAY "KEY R".
           MOVE "X001" TO XR.
           WRITE XR INVALID KEY DISPLAY "KEY X".
           MOVE "X002" TO XR.
           WRITE XR INVALID KEY DISPLAY "KEY X".
           MOVE "X003" TO XR.
           WRITE XR INVALID KEY DISPLAY "KEY X".
           CLOSE R X.
           OPEN I-O R X.
           READ R AT END DISPLAY "END R".
           READ R AT END DISPLAY "END R".
           MOVE 1 TO RK.
           DELETE R RECORD.
           DISPLAY "R " SR.
           READ X AT END DISPLAY "END X".
           READ X AT END DISPLAY "END X".
           MOVE "X001" TO XK.
           DELETE X RECORD.
           DISPLAY "X " SX.
           CLOSE R X.
           OPEN INPUT R X.
           READ R AT END DISPLAY "END R".
           DISPLAY RR.
           READ R AT END DISPLAY "END R".
           DISPLAY RR.
           READ X AT END DISPLAY "END X".
           DISPLAY XR.
           READ X AT END DISPLAY "END X".
           DISPLAY XR.
           CLOSE R X.
           STOP RUN.
