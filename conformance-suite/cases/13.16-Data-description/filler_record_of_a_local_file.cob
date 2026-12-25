      *>--- conformance-case
      *> id: filler_record_of_a_local_file
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7,
      *>    SR-13.16.3-7, 1985-SR-X.4.3.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR7 (§2014:13.16.2 SR7, §2002:13.14.2 SR7,
      *> §1985:X.4.3.3 SR5): a
      *> data-name is required "for any entry containing the GLOBAL or
      *> EXTERNAL clause, or for record descriptions associated with a
      *> file description entry that contains the EXTERNAL or GLOBAL
      *> clause".
      *> The file description entry of F has neither clause, so its
      *> first record may be called FILLER and its second have no
      *> entry-name at all; F-REC names the record area. An item of the
      *> working-storage section without the clauses may be FILLER too.
      *> The record that is
      *> written is read again.
      *> Fails if a compiler requires a data-name in every record
      *> description of the file section, or in every level 1 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06FRL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a06frl.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FILLER.
           05  F-A PIC X(2).
           05  F-B PIC X(3).
       01  PIC X(5).
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FILLER.
           05  W-A PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDE" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY F-A " " F-B " " W-A
           CLOSE F
           STOP RUN.
