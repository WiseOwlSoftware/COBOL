      *>--- conformance-case
      *> id: a_later_open_leaves_the_keys_of_the_file
      *> rules: [2002-GR-9.1.7.3-p4, GR-9.1.7.4-p4, 2014-GR-9.1.7.3-p4]
      *> accept: {from: 2002}
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.3: for each key "the number of such
      *> components, their length, and their relative positions
      *> within the record area are fixed file attributes and shall
      *> not be changed once the physical file has been created".
      *> F creates an indexed file with a prime key in characters 1
      *> to 4 and an alternate key in 5 to 7. G, assigned to the
      *> same file, has a prime key in 7 and 8 and no alternate
      *> key; it opens the file I-O and closes it. F then reads by
      *> its alternate key and by its prime key.
      *> The OPEN of G may succeed or fail: the implementor chooses
      *> the attributes it validates (§2002:14.8.26.3 GR8). A
      *> failed OPEN leaves the physical file as it is (GR25), its
      *> USE procedure runs before any choice of the implementor to
      *> end the run (§2002:14.8.45.3 GR7), makes the same check
      *> and ends the run itself; after an OPEN that succeeds
      *> nothing is written. Every implementation prints the same
      *> lines.
      *> Fails if the OPEN or the CLOSE of G changes the keys: F
      *> then finds a conflict, or a READ finds no record.
      *> The later texts have the same rule: §2014:9.1.7.3 p4 and
      *> §2023:9.1.7.4 p4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXKEYS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FXKEYS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               ALTERNATE RECORD KEY IS F-ALT
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "FXKEYS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-KEY
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-KEY  PIC X(4).
           05 F-ALT  PIC X(3).
           05 F-REST PIC X(5).
       FD  G.
       01  G-REC.
           05 G-LEAD PIC X(6).
           05 G-KEY  PIC X(2).
           05 G-REST PIC X(4).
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
           MOVE "CCC" TO F-ALT
           READ F KEY IS F-ALT
               INVALID KEY DISPLAY "NO ALTERNATE"
               NOT INVALID KEY DISPLAY F-REC
           END-READ
           MOVE "0002" TO F-KEY
           READ F KEY IS F-KEY
               INVALID KEY DISPLAY "NO PRIME"
               NOT INVALID KEY DISPLAY F-REC
           END-READ
           CLOSE F.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "0001CCCONE  " TO F-REC
           WRITE F-REC INVALID KEY DISPLAY "W1" END-WRITE
           MOVE "0002BBBTWO  " TO F-REC
           WRITE F-REC INVALID KEY DISPLAY "W2" END-WRITE
           CLOSE F
           OPEN I-O G
           CLOSE G
           PERFORM CHECK-PARA
           STOP RUN.
