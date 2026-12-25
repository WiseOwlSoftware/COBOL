      *>--- conformance-case
      *> id: a_later_open_leaves_the_suppress_when_attribute
      *> rules: [GR-9.1.6-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:9.1.6: "A physical file has several attributes that
      *> apply to the file at the time it is created and cannot be
      *> changed throughout the lifetime of the file." The SUPPRESS
      *> WHEN attribute is one of them.
      *> F creates an indexed file whose alternate key has the
      *> suppression value "5", and writes the records 1, 2 and 3 with
      *> the alternate keys 4, 5 and 6. G, assigned to the same file
      *> with the same keys and no SUPPRESS WHEN phrase, opens it I-O
      *> and closes it. F then finds the record 2 by its prime key and
      *> not by its alternate key, and reads 1 and 3 in the order of
      *> the alternate key (§2023:12.4.5.6.4 GR6, §2023:14.9.30.4
      *> GR21).
      *> The OPEN of G may succeed or fail: the implementor chooses
      *> the attributes it validates (§2023:14.9.27.4 GR10). If it
      *> fails, the USE procedure of G makes the same check and ends
      *> the run itself, before any choice of the implementor to end
      *> it. Every implementation prints the same lines.
      *> Fails if the OPEN or the CLOSE of G drops the attribute or
      *> builds the access path of the alternate key again without it:
      *> F then finds the record 2 by its alternate key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXSUPP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FXSUPP.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               ALTERNATE RECORD KEY IS F-ALT WITH DUPLICATES
                   SUPPRESS WHEN "5"
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "FXSUPP.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-KEY
               ALTERNATE RECORD KEY IS G-ALT WITH DUPLICATES
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-KEY  PIC X.
           05 F-ALT  PIC X.
       FD  G.
       01  G-REC.
           05 G-KEY  PIC X.
           05 G-ALT  PIC X.
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX.
       01  G-ST PIC XX.
       01  AT-THE-END PIC X VALUE "N".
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
           MOVE "2" TO F-KEY
           READ F KEY IS F-KEY
               INVALID KEY DISPLAY "NO RECORD 2"
               NOT INVALID KEY DISPLAY "PRIME KEY 2: " F-REC
           END-READ
           MOVE "5" TO F-ALT
           READ F KEY IS F-ALT
               INVALID KEY DISPLAY "ALTERNATE KEY 5: " F-ST
               NOT INVALID KEY DISPLAY "ALTERNATE KEY 5: " F-REC
           END-READ
           MOVE "4" TO F-ALT
           START F KEY IS NOT LESS THAN F-ALT
               INVALID KEY DISPLAY "NO START"
           END-START
           PERFORM UNTIL AT-THE-END = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO AT-THE-END
                   NOT AT END DISPLAY "NEXT " F-REC
               END-READ
           END-PERFORM
           CLOSE F.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "14" TO F-REC
           WRITE F-REC INVALID KEY DISPLAY "W1" END-WRITE
           MOVE "25" TO F-REC
           WRITE F-REC INVALID KEY DISPLAY "W2" END-WRITE
           MOVE "36" TO F-REC
           WRITE F-REC INVALID KEY DISPLAY "W3" END-WRITE
           CLOSE F
           OPEN I-O G
           CLOSE G
           PERFORM CHECK-PARA
           STOP RUN.
