      *>--- conformance-case
      *> id: 1985-SR-VIII_4_5_3-3-control
      *> rules: [1985-SR-VIII.4.5.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR3: "The NEXT phrase must be specified for
      *> files in dynamic access mode when records are to be retrieved
      *> sequentially." The program without the violation; the control
      *> of 1985-SR-VIII_4_5_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BRC1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "FIRST" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 NEXT RECORD AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
