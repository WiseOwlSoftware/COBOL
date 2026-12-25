      *>--- conformance-case
      *> id: delete-after-a-rewrite-or-a-start-85
      *> rules: [1985-GR-VIII.4.3.4-2, 1985-GR-IX.4.3.4-2,
      *>    1985-GR-IX.1.3.4-L2.5, 1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.4 GR2 and §1985:IX.4.3.4 GR2: "For files in the
      *> sequential access mode, the last input-output statement
      *> executed for file-name-1 prior to the execution of the DELETE
      *> statement must have been a successfully executed READ
      *> statement." A READ succeeds in each leg, but another successful
      *> statement stands between it and the DELETE: a REWRITE in the
      *> relative file L and in the indexed file X, a START in the
      *> indexed file Y. Each DELETE has the status 43
      *> (§1985:VIII.1.3.4, §1985:IX.1.3.4) and the record stays, as the
      *> REWRITE left it. A compiler in which only a DELETE or a failed
      *> READ cancels the READ deletes it. A critical status leaves what
      *> follows the USE procedure to the implementor, so each USE
      *> procedure shows its leg and goes on with the next one; that of
      *> Y ends the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609DRS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "m609drsl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SL.
           SELECT X ASSIGN TO "m609drsx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK FILE STATUS IS SX.
           SELECT Y ASSIGN TO "m609drsy.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS YK FILE STATUS IS SY.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  LR PIC X(4).
       FD  X.
       01  XR.
           05 XK PIC X(2).
           05 XV PIC X(2).
       FD  Y.
       01  YR.
           05 YK PIC X(2).
           05 YV PIC X(2).
       WORKING-STORAGE SECTION.
       01  SL PIC XX.
       01  SX PIC XX.
       01  SY PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON L.
       D1-P.
           DISPLAY "RELATIVE AFTER REWRITE " SL.
           CLOSE L.
           OPEN INPUT L.
           READ L AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " LR.
           CLOSE L.
           OPEN OUTPUT X.
           MOVE "K1OL" TO XR.
           WRITE XR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE X.
           OPEN I-O X.
           READ X AT END DISPLAY "NO RECORD OF X".
           MOVE "NE" TO XV.
           REWRITE XR INVALID KEY DISPLAY "NOT REWRITTEN".
           DISPLAY "INDEXED REWRITE " SX.
           DELETE X RECORD.
           DISPLAY "INDEXED RECORD DELETED".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON X.
       D2-P.
           DISPLAY "INDEXED AFTER REWRITE " SX.
           CLOSE X.
           OPEN INPUT X.
           READ X AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " XR.
           CLOSE X.
           OPEN OUTPUT Y.
           MOVE "K1AA" TO YR.
           WRITE YR INVALID KEY DISPLAY "NOT WRITTEN".
           MOVE "K2BB" TO YR.
           WRITE YR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE Y.
           OPEN I-O Y.
           READ Y AT END DISPLAY "NO RECORD OF Y".
           MOVE "K2" TO YK.
           START Y KEY IS EQUAL TO YK
               INVALID KEY DISPLAY "NOT STARTED".
           DISPLAY "INDEXED START " SY.
           DELETE Y RECORD.
           DISPLAY "INDEXED RECORD DELETED".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON Y.
       D3-P.
           DISPLAY "INDEXED AFTER START " SY.
           CLOSE Y.
           OPEN INPUT Y.
           READ Y AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " YR.
           READ Y AT END DISPLAY "NONE LEFT".
           DISPLAY "LEFT " YR.
           CLOSE Y.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT L.
           MOVE "OLD1" TO LR.
           WRITE LR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE L.
           OPEN I-O L.
           READ L AT END DISPLAY "NO RECORD OF L".
           MOVE "NEW1" TO LR.
           REWRITE LR.
           DISPLAY "RELATIVE REWRITE " SL.
           DELETE L RECORD.
           DISPLAY "RELATIVE RECORD DELETED".
           STOP RUN.
