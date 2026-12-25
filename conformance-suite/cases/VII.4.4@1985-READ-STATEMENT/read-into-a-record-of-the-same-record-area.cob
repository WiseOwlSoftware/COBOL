      *>--- conformance-case
      *> id: read-into-a-record-of-the-same-record-area
      *> rules: [2002-SR-14.8.29.2-2, 1985-SR-VII.4.4.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: read-into-a-record-of-the-same-record-area-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR2: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area." §1985:VII.4.4.3 SR1 says
      *> the same with "must".
      *> G-REC is a record of another file, and the SAME RECORD AREA
      *> clause gives F and G one record area: "This is equivalent to an
      *> implicit redefinition of the area" (§1985:VII.2.13.4 GR2,
      *> §2002:12.3.6.3 GR2). A compiler that compares only the records
      *> of the file of the statement accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031srf.dat".
           SELECT G ASSIGN TO "m1031srg.dat".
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
           OPEN INPUT F.
<<         READ F INTO G-REC AT END DISPLAY "NO RECORD".
           DISPLAY G-REC.
           CLOSE F G.
           STOP RUN.
