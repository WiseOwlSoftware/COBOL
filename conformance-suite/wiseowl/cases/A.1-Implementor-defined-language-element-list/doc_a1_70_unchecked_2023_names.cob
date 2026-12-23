      *>--- conformance-case
      *> id: doc_a1_70_unchecked_2023_names
      *> rules: [DOC-A.1-70]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> The names that are new at 2023 (§2023:14.6.13.1.3 GR8):
      *> EC-EXTERNAL-FORMAT-CONFLICT  the CALL proceeds and both
      *>     elements use the one storage area.
      *> EC-EXTERNAL-DATA-MISMATCH  the CALL proceeds.
      *> EC-FUNCTION-ARG-OMITTED  the parameter reads as spaces.
      *> EC-I-O-RECORD-CONTENT  status 71 is stored, goes on.
      *> EC-FLOW-APPLY-COMMIT  the clause is inactive: the ROLLBACK
      *>     leaves W as it was changed.
      *> EC-FLOW-COMMIT, EC-FLOW-ROLLBACK  the statement is not
      *>     executed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOCA170F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           MOVE "RRRR" TO R
           MOVE A TO R
           GOBACK.
       END FUNCTION DOCA170F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA170.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOCA170F.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "doca170x.dat".
           SELECT LS ASSIGN TO "doca170l.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS SL.
           SELECT SF ASSIGN TO "doca170s".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL LINAGE IS L1 LINES.
       01 XR PIC X(4).
       FD LS.
       01 LR PIC X(4).
       SD SF.
       01 SR PIC X.
       WORKING-STORAGE SECTION.
       01 L1 PIC 99 EXTERNAL.
       01 SL PIC XX.
       01 SH IS EXTERNAL.
          05 A PIC X(4).
       PROCEDURE DIVISION.
       M SECTION.
       M-P.
           MOVE "GOOD" TO A
           CALL "DOCA170B"
           DISPLAY "FORMAT-CONFLICT [" A "]"
           CALL "DOCA170C"
           DISPLAY "DATA-MISMATCH GOES ON"
           DISPLAY "FUNCTION OMITTED [" DOCA170F(OMITTED) "]"
           OPEN OUTPUT LS
           MOVE X"41000141" TO LR
           WRITE LR
           DISPLAY "RECORD-CONTENT " SL
           CLOSE LS
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IP OUTPUT PROCEDURE OP
           DISPLAY "END"
           STOP RUN.
       IP SECTION.
       I-P.
           CALL "DOCA170D"
           CALL "DOCA170E".
       OP SECTION.
       O-P.
           RETURN SF AT END DISPLAY "NONE" END-RETURN.
       END PROGRAM DOCA170.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA170B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SH IS EXTERNAL.
          05 A PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "DOCA170B RUNS [" A(1:4) "]"
           MOVE "BADBADBA" TO A
           GOBACK.
       END PROGRAM DOCA170B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA170C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "doca170x.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL LINAGE IS L2 LINES.
       01 XR PIC X(4).
       WORKING-STORAGE SECTION.
       01 L2 PIC 99 EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "DOCA170C RUNS"
           GOBACK.
       END PROGRAM DOCA170C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA170D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
           MOVE "Z" TO W
           ROLLBACK
           DISPLAY "APPLY-COMMIT " W
           GOBACK.
       END PROGRAM DOCA170D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA170E.
       PROCEDURE DIVISION.
           COMMIT
           DISPLAY "COMMIT GOES ON"
           ROLLBACK
           DISPLAY "ROLLBACK GOES ON"
           GOBACK.
       END PROGRAM DOCA170E.
