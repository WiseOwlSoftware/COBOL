      *>--- conformance-case
      *> id: delete-after-a-read-at-end-85
      *> rules: [1985-GR-VIII.4.3.4-2, 1985-GR-IX.4.3.4-2,
      *>    1985-GR-IX.1.3.4-L2.5, 1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.4 GR2 and §1985:IX.4.3.4 GR2: "For files in the
      *> sequential access mode, the last input-output statement
      *> executed for file-name-1 prior to the execution of the DELETE
      *> statement must have been a successfully executed READ
      *> statement." The last statement is a READ that met the end of
      *> the file, so the DELETE has the status 43 (§1985:VIII.1.3.4,
      *> §1985:IX.1.3.4) and the one record stays. A critical status
      *> leaves what follows the USE procedure to the implementor, so
      *> each USE procedure goes on: that of the relative file L reads
      *> its record back and does the same with the indexed file X,
      *> that of X ends the run. A compiler that remembers only that
      *> the last statement was a READ deletes the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "A3DAEL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SL.
           SELECT X ASSIGN TO "A3DAEX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  LR PIC X(4).
       FD  X.
       01  XR.
           05 XK PIC X(4).
       WORKING-STORAGE SECTION.
       01  SL PIC XX.
       01  SX PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON L.
       D1-P.
           DISPLAY "RELATIVE DELETE " SL.
           CLOSE L.
           OPEN INPUT L.
           READ L AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " LR.
           CLOSE L.
           OPEN OUTPUT X.
           MOVE "BBBB" TO XR.
           WRITE XR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE X.
           OPEN I-O X.
           READ X AT END DISPLAY "NO FIRST RECORD".
           READ X AT END DISPLAY "INDEXED READ " SX.
           DELETE X RECORD.
           DISPLAY "INDEXED RECORD DELETED".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON X.
       D2-P.
           DISPLAY "INDEXED DELETE " SX.
           CLOSE X.
           OPEN INPUT X.
           READ X AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " XR.
           CLOSE X.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT L.
           MOVE "AAAA" TO LR.
           WRITE LR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE L.
           OPEN I-O L.
           READ L AT END DISPLAY "NO FIRST RECORD".
           READ L AT END DISPLAY "RELATIVE READ " SL.
           DELETE L RECORD.
           DISPLAY "RELATIVE RECORD DELETED".
           STOP RUN.
