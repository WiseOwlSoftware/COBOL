      *>--- conformance-case
      *> id: a_later_open_leaves_the_record_type_of_the_file
      *> rules: [GR-9.1.6-p1, 2014-GR-9.1.6-p1, 2002-GR-9.1.6-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2023:9.1.6 (§2014:9.1.6, §2002:9.1.6): the attributes of a
      *> physical file "apply to the file at the time it is created and
      *> cannot be changed throughout the lifetime of the file".
      *> "The record type (fixed or variable)" is one of them.
      *> F creates a sequential file of fixed-length records of 12
      *> characters. G, assigned to the same file with a RECORD IS
      *> VARYING clause of the same maximum, opens it EXTEND and closes
      *> it. F, whose description is the one of the creation, then opens
      *> it and reads the two records.
      *> The OPEN of G may succeed or fail: the implementor chooses
      *> the attributes it validates (§2002:14.8.26.3 GR8,
      *> §2014:14.9.26.3 GR8, §2023:14.9.27.4 GR10). If it fails, the
      *> USE procedure of G makes the same check and ends the run
      *> itself, before any choice of the implementor to end it. After
      *> an OPEN that succeeds nothing is written. Every implementation
      *> prints the same lines.
      *> Fails if the OPEN or the CLOSE of G makes the file one of
      *> variable-length records: F then finds a conflict, or other
      *> records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXRTYP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FXRTYP.DAT"
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "FXRTYP.DAT"
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 12 CHARACTERS.
       01  F-REC PIC X(12).
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 12 CHARACTERS
               DEPENDING ON G-LEN.
       01  G-REC PIC X(12).
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX.
       01  G-ST PIC XX.
       01  G-LEN PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       G-ERR-PARA.
           PERFORM CHECK-PARA
           STOP RUN.
       CHECK-PARA.
           OPEN INPUT F
           DISPLAY "REOPEN " F-ST
           READ F AT END DISPLAY "END 1"
               NOT AT END DISPLAY F-ST " " F-REC END-READ
           READ F AT END DISPLAY "END 2"
               NOT AT END DISPLAY F-ST " " F-REC END-READ
           READ F AT END DISPLAY "NO MORE"
               NOT AT END DISPLAY "MORE" END-READ
           CLOSE F.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "RECORD-ONE-A" TO F-REC
           WRITE F-REC
           MOVE "RECORD-TWO-B" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN EXTEND G
           CLOSE G
           PERFORM CHECK-PARA
           STOP RUN.
