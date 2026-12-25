      *>--- conformance-case
      *> id: e85-idx-open-of-open-file
      *> rules: [1985-GR-IX.4.4.4-19]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR19: "If the execution of the OPEN statement
      *> is unsuccessful, the physical file is not affected", then the
      *> I-O status is set and the USE procedure executed. X is open
      *> INPUT; the OPEN OUTPUT ends with 41 (§1985:IX.1.3.4). The USE
      *> procedure closes the file and reads its record back. An OPEN
      *> that creates the file anew before it fails leaves none. The
      *> indexed twin of e85-rel-open-of-open-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3IOO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "A3IOO.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR.
           05 XK PIC X(2).
           05 XV PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON X.
       D1-P.
           DISPLAY "OPEN AFTER OPEN " ST.
           CLOSE X.
           MOVE SPACES TO XR.
           OPEN INPUT X.
           READ X AT END DISPLAY "X IS EMPTY".
           DISPLAY "RECORD " XR.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT X.
           MOVE "ABCD" TO XR.
           WRITE XR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE X.
           OPEN INPUT X.
           OPEN OUTPUT X.
           DISPLAY "X OPENED AGAIN".
           STOP RUN.
