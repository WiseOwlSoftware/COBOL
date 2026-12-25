      *>--- conformance-case
      *> id: pb810_read_46_takes_no_at_end-indexed-use-85
      *> rules: [1985-GR-IX.4.5.4-4, 1985-GR-IX.1.3.4-L2.5,
      *>    1985-GR-IX.4.5.4-12]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR4: "If the file position indicator indicates
      *> that no valid next record has been established, execution of
      *> the READ statement is unsuccessful." Sequential READs make
      *> K001 and then K003 available (the first greater key each
      *> time), the third is at end (its AT END phrase runs), and a
      *> fourth finds no valid next record established: status 46
      *> (§1985:IX.1.3.4 GRL2.5e.3). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688817.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688817.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK
               FILE STATUS IS XFS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IXR.
          02 XK PIC X(4).
          02 XD PIC X(2).
       WORKING-STORAGE SECTION.
       01 XFS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IXF.
       D1P.
           DISPLAY "USE " XFS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT IXF.
           MOVE "K001V1" TO IXR.
           WRITE IXR INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K003V3" TO IXR.
           WRITE IXR INVALID KEY DISPLAY "W3 INVALID".
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "R1 AT-END " XFS.
           DISPLAY "R1 " XFS " " IXR.
           READ IXF AT END DISPLAY "R2 AT-END " XFS.
           DISPLAY "R2 " XFS " " IXR.
           READ IXF AT END DISPLAY "R3 AT-END " XFS.
           READ IXF.
           STOP RUN.
