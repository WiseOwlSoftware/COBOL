      *>--- conformance-case
      *> id: sharing_clause_each_mode
      *> rules: [FMT-12.4.5.15.2, 2002-FMT-12.3.4.15.1,
      *>    2014-FMT-12.4.4.14.1, FMT-12.4.5.1, 2002-FMT-12.3.4.1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.14.1, the general format: SHARING WITH ALL OTHER,
      *> NO OTHER or READ ONLY, where WITH and OTHER are optional
      *> words. The three modes are written with them for the files
      *> F-ALL, F-NO and F-RO and without them for G-ALL, G-NO and
      *> G-RO.
      *> Each file is written and read back through the only file
      *> connector that ever opens it, so no sharing conflict arises
      *> and no concurrent access is asked of the device (§2014:9.1.14:
      *> "The implementor shall specify which devices allow concurrent
      *> access to a physical file"). Fails if a form is refused or a
      *> file is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHARFORM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-ALL ASSIGN TO "sharall.dat"
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-NO ASSIGN TO "sharno.dat"
               SHARING WITH NO OTHER.
           SELECT F-RO ASSIGN TO "sharro.dat"
               SHARING WITH READ ONLY
               LOCK MODE IS AUTOMATIC.
           SELECT G-ALL ASSIGN TO "sharall2.dat"
               SHARING ALL
               LOCK MODE IS MANUAL.
           SELECT G-NO ASSIGN TO "sharno2.dat"
               SHARING NO.
           SELECT G-RO ASSIGN TO "sharro2.dat"
               SHARING READ ONLY.
       DATA DIVISION.
       FILE SECTION.
       FD  F-ALL.
       01  F-ALL-REC PIC X(9).
       FD  F-NO.
       01  F-NO-REC PIC X(9).
       FD  F-RO.
       01  F-RO-REC PIC X(9).
       FD  G-ALL.
       01  G-ALL-REC PIC X(9).
       FD  G-NO.
       01  G-NO-REC PIC X(9).
       FD  G-RO.
       01  G-RO-REC PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-ALL F-NO F-RO G-ALL G-NO G-RO
           MOVE "ALL OTHER" TO F-ALL-REC
           WRITE F-ALL-REC
           MOVE "NO OTHER" TO F-NO-REC
           WRITE F-NO-REC
           MOVE "READ ONLY" TO F-RO-REC
           WRITE F-RO-REC
           MOVE "ALL" TO G-ALL-REC
           WRITE G-ALL-REC
           MOVE "NO" TO G-NO-REC
           WRITE G-NO-REC
           MOVE "READONLY" TO G-RO-REC
           WRITE G-RO-REC
           CLOSE F-ALL F-NO F-RO G-ALL G-NO G-RO
           OPEN INPUT F-ALL F-NO F-RO G-ALL G-NO G-RO
           READ F-ALL AT END DISPLAY "LOST"
               NOT AT END DISPLAY F-ALL-REC
           END-READ
           READ F-NO AT END DISPLAY "LOST"
               NOT AT END DISPLAY F-NO-REC
           END-READ
           READ F-RO AT END DISPLAY "LOST"
               NOT AT END DISPLAY F-RO-REC
           END-READ
           READ G-ALL AT END DISPLAY "LOST"
               NOT AT END DISPLAY G-ALL-REC
           END-READ
           READ G-NO AT END DISPLAY "LOST"
               NOT AT END DISPLAY G-NO-REC
           END-READ
           READ G-RO AT END DISPLAY "LOST"
               NOT AT END DISPLAY G-RO-REC
           END-READ
           CLOSE F-ALL F-NO F-RO G-ALL G-NO G-RO
           STOP RUN.
