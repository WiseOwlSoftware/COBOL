      *>--- conformance-case
      *> id: suite14_select_when_all_records
      *> rules: [SR-13.18.51.3-2, 2014-SR-13.18.51.2-2,
      *>    2002-SR-13.16.49.2-2, DOC-A.4.8-2, 2014-DOC-A.4.7-2]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.2 SR2: "If a SELECT WHEN clause is specified
      *> for any record description entry associated with a given
      *> file-name, then a SELECT WHEN clause shall be specified for
      *> all record description entries associated with that
      *> file-name."
      *> The legal side: each of the three records of F has the clause,
      *> the last with OTHER, and no record of the file H has it: the
      *> rule is about one file-name at a time.
      *> The condition-names are values of the same position, usage and
      *> size of each record (SR4). Neither file has a CODE-SET or
      *> FORMAT clause, so a selection converts nothing, and the
      *> implementor says only whether one is made (GR5); with OTHER
      *> one is always made (GR3). Each record is read back as it was
      *> written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SELWA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14selwf.dat".
           SELECT H ASSIGN TO "s14selwh.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RA SELECT WHEN IS-A.
           05  KA PIC X.
               88  IS-A VALUE "A".
           05  DA PIC X(4).
       01  RB SELECT WHEN IS-B.
           05  KB PIC X.
               88  IS-B VALUE "B".
           05  DB1 PIC X(2).
           05  DB2 PIC X(2).
       01  RO SELECT WHEN OTHER.
           05  KO PIC X.
           05  DO1 PIC X(4).
       FD  H.
       01  HA PIC X(5).
       01  HB PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F H
           MOVE "A1111" TO RA
           WRITE RA
           MOVE "B2233" TO RB
           WRITE RB
           MOVE "C4444" TO RO
           WRITE RO
           MOVE "HAHAH" TO HA
           WRITE HA
           CLOSE F H
           OPEN INPUT F H
           PERFORM UNTIL EOF-SW = "Y"
               READ F
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-P
               END-READ
           END-PERFORM
           READ H
               AT END DISPLAY "?"
               NOT AT END DISPLAY "H " HB
           END-READ
           CLOSE F H
           STOP RUN.
       SHOW-P.
           EVALUATE KO
               WHEN "A" DISPLAY "RA " DA
               WHEN "B" DISPLAY "RB " DB1 " " DB2
               WHEN OTHER DISPLAY "RO " KO DO1
           END-EVALUATE.
