      *>--- conformance-case
      *> id: a_later_open_leaves_the_code_set_of_the_file
      *> rules: [GR-9.1.6-p1, 2014-GR-9.1.6-p1, 2002-GR-9.1.6-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-27, A.3-34]
      *> source-format: fixed
      *>---
      *> §2023:9.1.6 (§2014:9.1.6, §2002:9.1.6): the attributes of a
      *> physical file "apply to the file at the time it is created and
      *> cannot be changed throughout the lifetime of the file".
      *> The code set is one of them.
      *> F creates a sequential file whose records have the coded
      *> character set of SUITE-CODE-NAME on the medium: each native
      *> character is replaced on output, and the other way round on
      *> input (§2023:13.18.13.4 GR6). G, assigned to the same file without a CODE-SET clause
      *> and so with the native character set, opens it EXTEND and
      *> closes it. F, whose description is the one of the creation,
      *> then opens it and reads the two records as they were written.
      *> The OPEN of G may succeed or fail: the implementor chooses
      *> the attributes it validates (§2002:14.8.26.3 GR8,
      *> §2014:14.9.26.3 GR8, §2023:14.9.27.4 GR10). If it fails, the
      *> USE procedure of G makes the same check and ends the run
      *> itself, before any choice of the implementor to end it. After
      *> an OPEN that succeeds nothing is written. Every implementation
      *> prints the same lines.
      *> Fails if the OPEN or the CLOSE of G gives the file the native
      *> code set: F then finds a conflict, or reads other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXCSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FXCSET.DAT"
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "FXCSET.DAT"
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS OTHER-SET.
       01  F-REC PIC X(8).
       FD  G.
       01  G-REC PIC X(8).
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
           MOVE "ABC 0129" TO F-REC
           WRITE F-REC
           MOVE "XYZ 3478" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN EXTEND G
           CLOSE G
           PERFORM CHECK-PARA
           STOP RUN.
