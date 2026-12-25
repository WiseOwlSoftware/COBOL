      *>--- conformance-case
      *> id: pb7907_record_key_name_nearest_declaring_element
      *> rules: [GR-8.4.6.2.1-3, 2002-GR-8.4.5.1.1-p1, GR-8.4.6.2.2-p1,
      *>    2002-GR-8.4.5.1.3-p1, 2014-GR-8.4.5.1.3-p1,
      *>    GR-8.4.6.2.4-p1, 2002-GR-8.4.5.1-3, 2014-GR-8.4.5.1-3]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> kb/Work PB7907 - a record-key-name is one of the names of
      *> 8.4.6.2.1, ranked with the names of every other class.
      *> 8.4.6.2.1 GR1: the set is "all names that are defined in
      *> source element B and all global names" of its containers; GR3
      *> a) "If the name is declared in source element B, the item in
      *> source element B is the referenced item", b) else the nearest
      *> container's. 8.4.6.2.4: a record-key-name is "global if the
      *> GLOBAL clause is specified in the file description entry for
      *> that file". COBOL-2002: 8.4.5.1 and 8.4.5.1.3; COBOL-2014:
      *> 8.4.5.1 and 8.4.5.1.3, the same words.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   ITEM    the key of the program's own file F, beside a GLOBAL
      *>           data item SKEY of its container. Counting both reads
      *>           KEY IS SKEY as ambiguous and refuses it.
      *>   FILE    the key of the program's own file G, beside the key
      *>           SKEY of a GLOBAL file of its container.
      *>   GLOBAL  the program declares no SKEY: the key of the GLOBAL
      *>           file H of the nearer container, not the data item of
      *>           the outermost program.
      *>   DATA    the program with no nearer SKEY still reaches the
      *>           GLOBAL data item by the same spelling.
      *> READ takes the first record written, START the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907OUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SKEY GLOBAL PIC X(5) VALUE "GLOBL".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB7907ITM"
           CALL "PB7907MID"
           CALL "PB7907DAT"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907ITM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "PB7907F.DAT" INDEXED ACCESS DYNAMIC
             RECORD KEY SKEY SOURCE IS F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
         05 F1 PIC X(2).
         05 F-D PIC X(2).
         05 F2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAf1BB" TO FR  WRITE FR
           MOVE "CCf2DD" TO FR  WRITE FR
           CLOSE F
           OPEN INPUT F
           MOVE "AA__BB" TO FR
           READ F KEY IS SKEY
             INVALID KEY DISPLAY "ITEM READ BAD"
             NOT INVALID KEY DISPLAY "ITEM READ " F-D
           END-READ
           MOVE "CC__DD" TO FR
           START F KEY IS = SKEY
             INVALID KEY DISPLAY "ITEM START BAD"
             NOT INVALID KEY
               READ F NEXT RECORD END-READ
               DISPLAY "ITEM START " F-D
           END-START
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM PB7907ITM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907MID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H ASSIGN "PB7907H.DAT" INDEXED ACCESS DYNAMIC
             RECORD KEY SKEY SOURCE IS H1 H2.
       DATA DIVISION.
       FILE SECTION.
       FD H GLOBAL.
       01 HR.
         05 H1 PIC X(2).
         05 H-D PIC X(2).
         05 H2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT H
           MOVE "AAh1BB" TO HR  WRITE HR
           MOVE "CCh2DD" TO HR  WRITE HR
           CLOSE H
           CALL "PB7907OWN"
           CALL "PB7907INH"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907OWN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN "PB7907G.DAT" INDEXED ACCESS DYNAMIC
             RECORD KEY SKEY SOURCE IS G1 G2.
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 GR.
         05 G1 PIC X(2).
         05 G-D PIC X(2).
         05 G2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT G
           MOVE "AAg1BB" TO GR  WRITE GR
           MOVE "CCg2DD" TO GR  WRITE GR
           CLOSE G
           OPEN INPUT G
           MOVE "AA__BB" TO GR
           READ G KEY IS SKEY
             INVALID KEY DISPLAY "FILE READ BAD"
             NOT INVALID KEY DISPLAY "FILE READ " G-D
           END-READ
           MOVE "CC__DD" TO GR
           START G KEY IS = SKEY
             INVALID KEY DISPLAY "FILE START BAD"
             NOT INVALID KEY
               READ G NEXT RECORD END-READ
               DISPLAY "FILE START " G-D
           END-START
           CLOSE G
           EXIT PROGRAM.
       END PROGRAM PB7907OWN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907INH.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT H
           MOVE "AA__BB" TO HR
           READ H KEY IS SKEY
             INVALID KEY DISPLAY "GLOBAL READ BAD"
             NOT INVALID KEY DISPLAY "GLOBAL READ " H-D
           END-READ
           MOVE "CC__DD" TO HR
           START H KEY IS = SKEY
             INVALID KEY DISPLAY "GLOBAL START BAD"
             NOT INVALID KEY
               READ H NEXT RECORD END-READ
               DISPLAY "GLOBAL START " H-D
           END-START
           CLOSE H
           EXIT PROGRAM.
       END PROGRAM PB7907INH.
       END PROGRAM PB7907MID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907DAT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DATA " SKEY
           EXIT PROGRAM.
       END PROGRAM PB7907DAT.
       END PROGRAM PB7907OUT.
