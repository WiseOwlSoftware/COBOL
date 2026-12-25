      *>--- conformance-case
      *> id: pb6888-rel-exception-not-invalid-key-85
      *> rules: [1985-GR-VIII.1.3.5-L2.1, 1985-GR-VIII.1.3.5-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of the DYNF leg of g85_f16_02. §1985:VIII.1.3.5 GRL2.1:
      *> "If an exception condition which is not an invalid key condition exists, control is
      *> transferred according to the rules of the USE statement following the execution of any
      *> USE AFTER EXCEPTION procedure associated with the file connector." A WRITE to a file
      *> open INPUT is no invalid key condition (status 48, §1985:VIII.1.3.4 GRL2.5), so
      *> neither its INVALID KEY nor its NOT INVALID KEY phrase runs: the USE procedure does, and
      *> it ends the run unit with STOP RUN (one critical status in the run). The first WRITE
      *> succeeds and shows the NOT INVALID KEY branch as the contrast.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888EX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYNF ASSIGN TO "pb6888exd.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK2
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  DYNF
           LABEL RECORDS ARE STANDARD.
       01  RDREC               PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS2                 PIC XX.
       01  RK2                 PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-DYNF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYNF.
       D-DYNF-P.
           DISPLAY "USE2 " FS2.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-DYNF.
           OPEN OUTPUT DYNF.
           MOVE 1 TO RK2.
           MOVE "DREC1" TO RDREC.
           WRITE RDREC
               INVALID KEY DISPLAY "IK-W0"
               NOT INVALID KEY DISPLAY "NIK-W0"
           END-WRITE.
           CLOSE DYNF.
           OPEN INPUT DYNF.
           MOVE 2 TO RK2.
           WRITE RDREC
               INVALID KEY DISPLAY "IK-W"
               NOT INVALID KEY DISPLAY "NIK-W"
           END-WRITE.
           DISPLAY "NOT REACHED".
           STOP RUN.
