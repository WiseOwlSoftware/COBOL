      *>--- conformance-case
      *> id: 1985-SR-VIII_4_5_3-3
      *> rules: [1985-SR-VIII.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VIII_4_5_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR3: "The NEXT phrase must be specified for
      *> files in dynamic access mode when records are to be retrieved
      *> sequentially." F1 is in dynamic access mode. The AT END phrase
      *> belongs to the sequential retrieval alone (format 1 of the
      *> READ statement), and the statement has no NEXT phrase: no text
      *> breaks the rule without breaking a format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BRF1.DAT"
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
<<         READ F1 RECORD AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
