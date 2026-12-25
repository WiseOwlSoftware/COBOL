      *>--- conformance-case
      *> id: 1985-SR-IX_4_5_3-5
      *> rules: [1985-SR-IX.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IX_4_5_3-5-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR5: "The NEXT phrase must be specified for
      *> files in dynamic access mode, when records are to be retrieved
      *> sequentially." F1 is in dynamic access mode. The AT END phrase
      *> belongs to the sequential retrieval alone (format 1 of the
      *> READ statement), and the statement has no NEXT phrase: no text
      *> breaks the rule without breaking a format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CWF1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "K1ONE" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F1.
           OPEN INPUT F1.
<<         READ F1 RECORD AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
