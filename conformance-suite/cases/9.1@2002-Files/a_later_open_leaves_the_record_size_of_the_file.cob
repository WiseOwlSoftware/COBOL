      *>--- conformance-case
      *> id: a_later_open_leaves_the_record_size_of_the_file
      *> rules: [2002-GR-9.1.6-p1, 2014-GR-9.1.6-p1, GR-9.1.6-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:9.1.6: the attributes of a physical file "apply to
      *> the file at the time it is created and cannot be changed
      *> throughout the lifetime of the file"; the maximum logical
      *> record size is one, and the only one shown here (the keys:
      *> a_later_open_leaves_the_keys_of_the_file).
      *> F creates a sequential file of records of 12 characters.
      *> G, assigned to the same file with a record of 20, opens it
      *> EXTEND and closes it. F, whose description is the one of
      *> the creation, then opens it and reads the two records.
      *> The OPEN of G may succeed or fail: the implementor chooses
      *> the attributes it validates (§2002:14.8.26.3 GR8). A
      *> failed OPEN leaves the physical file as it is (GR25), its
      *> USE procedure runs before any choice of the implementor to
      *> end the run (§2002:14.8.45.3 GR7), makes the same check
      *> and ends the run itself; after an OPEN that succeeds
      *> nothing is written. Every implementation prints the same
      *> lines.
      *> Fails if the OPEN or the CLOSE of G gives the file another
      *> record size: F then finds a conflict, or other records.
      *> The later texts have the same rules: §2014:9.1.6 p1 and
      *> §2023:9.1.6 p1; for the OPEN of G, §2014:14.9.26.3 GR8 and
      *> §2023:14.9.27.4 GR10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FXSIZE.DAT"
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "FXSIZE.DAT"
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(12).
       FD  G.
       01  G-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX.
       01  G-ST PIC XX.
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
