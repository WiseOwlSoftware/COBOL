      *>--- conformance-case
      *> id: 1985-GR-VII_4_3_4-4-use-48-85
      *> rules: [1985-GR-VII.4.3.4-4, 1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> Table 2 of the OPEN statement: READ is permitted in the
      *> input and I-O modes, WRITE in the output and extend modes,
      *> REWRITE in the I-O mode; each permitted use succeeds (00)
      *> and a WRITE to a file open in the input mode ends 48.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-4 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C148.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c1u48.dat"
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
           DISPLAY "USE " SQ-STATUS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-OUTPUT.
           OPEN OUTPUT SQ-FILE.
           DISPLAY "OPEN OUTPUT      " SQ-STATUS.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "OUTPUT WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-INPUT.
           OPEN INPUT SQ-FILE.
           DISPLAY "OPEN INPUT       " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "INPUT READ       " SQ-STATUS.
           CLOSE SQ-FILE.
       P-I-O.
           OPEN I-O SQ-FILE.
           DISPLAY "OPEN I-O         " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "I-O READ         " SQ-STATUS.
           MOVE "REC-0003" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "I-O REWRITE      " SQ-STATUS.
           CLOSE SQ-FILE.
       P-EXTEND.
           OPEN EXTEND SQ-FILE.
           DISPLAY "OPEN EXTEND      " SQ-STATUS.
           MOVE "REC-0005" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "EXTEND WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-MISUSE.
           OPEN INPUT SQ-FILE.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "UNREACHED".
           STOP RUN.
