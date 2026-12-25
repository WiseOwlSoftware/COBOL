      *>--- conformance-case
      *> id: rewrite-from-a-record-of-the-same-record-area
      *> rules: [2002-SR-14.8.33.2-1, 1985-SR-VII.4.5.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: rewrite-from-a-record-of-the-same-record-area-control
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR1: "Record-name-1 and identifier-1 shall not
      *> reference the same storage area." §1985:VII.4.5.3 SR1 says the
      *> same with "must".
      *> G-REC is a record of another file, and the SAME RECORD AREA
      *> clause gives F and G one record area: "This is equivalent to an
      *> implicit redefinition of the area" (§1985:VII.2.13.4 GR2,
      *> §2002:12.3.6.3 GR2). A compiler that compares only the records
      *> of the file of the statement accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031swf.dat".
           SELECT G ASSIGN TO "m1031swg.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-K PIC X.
           05  F-D PIC X(3).
       FD  G.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G.
           MOVE "FREC" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE "GREC" TO G-REC.
<<         REWRITE F-REC FROM G-REC.
           CLOSE F G.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
