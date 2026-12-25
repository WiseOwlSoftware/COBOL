      *>--- conformance-case
      *> id: 1985-GR-VII_4_4_4-12-use-85
      *> rules: [1985-GR-VII.4.4.4-12, 1985-GR-VII.1.3.5-L2.4,
      *>     1985-GR-VII.4.4.4-11, 1985-GR-VII.4.4.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR12: "the file position indicator is set to
      *> indicate that no valid next record has been established"
      *> §1985:VII.1.3.5: "The preceding READ statement caused an at
      *> end condition"
      *> After the unsuccessful READ that found the end of the file
      *> no valid next record is established: the next READ is not an
      *> at end condition but 46, which the AT END phrase does not
      *> take, and the USE procedure runs.
      *> Sibling of the withdrawn 1985-GR-VII_4_4_4-12 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C2U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c2u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-READ.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE
               AT END DISPLAY "READ 1 AT END"
               NOT AT END DISPLAY "READ 1 " SQ-REC
           END-READ.
           DISPLAY "READ 1 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 2 AT END"
               NOT AT END DISPLAY "READ 2 " SQ-REC
           END-READ.
           DISPLAY "READ 2 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 3 AT END"
               NOT AT END DISPLAY "READ 3 " SQ-REC
           END-READ.
           DISPLAY "READ 3 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 4 AT END"
               NOT AT END DISPLAY "READ 4 NOT AT END"
           END-READ.
           DISPLAY "UNREACHED".
           STOP RUN.
