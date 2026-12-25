      *>--- conformance-case
      *> id: 1985-GR-III_2-p171-write-85
      *> rules: [1985-GR-III.2-p171]
      *> flag: {kind: syntax, at: [85], why: "the SD entry of the record
      *>    named is in the text"}
      *> control: 1985-GR-III_2-p171-control-85
      *> source-format: fixed
      *>---
      *> §1985:III.2 p171: "The merge file is created and can be used
      *> only by the merge function." (§1985:XI.3.2.3 SR3 says it of the
      *> statements: "no input-output statements may be executed for
      *> this sort or merge file".) The marked WRITE statement names the
      *> record of the merge file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P171CTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "p171a.dat".
           SELECT F2 ASSIGN TO "p171b.dat".
           SELECT OF-FILE ASSIGN TO "p171o.dat".
           SELECT MF ASSIGN TO "p171m.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-R PIC X(2).
       FD  F2.
       01  F2-R PIC X(2).
       FD  OF-FILE.
       01  OF-R PIC X(2).
       SD  MF.
       01  MF-R.
           05  MK PIC 9.
           05  MV PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "1A" TO F1-R.
           WRITE F1-R.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "2B" TO F2-R.
           WRITE F2-R.
           CLOSE F2.
           OPEN OUTPUT OF-FILE.
           MERGE MF ON ASCENDING KEY MK
               USING F1 F2
               OUTPUT PROCEDURE IS TAKE-SEC.
           CLOSE OF-FILE.
           OPEN INPUT OF-FILE.
           READ OF-FILE AT END DISPLAY "END".
           DISPLAY OF-R.
           READ OF-FILE AT END DISPLAY "END".
           DISPLAY OF-R.
           CLOSE OF-FILE.
           STOP RUN.
       TAKE-SEC SECTION.
       TAKE-1.
           RETURN MF AT END GO TO TAKE-EXIT.
           MOVE MF-R TO OF-R.
<<         WRITE MF-R.
           GO TO TAKE-1.
       TAKE-EXIT.
           EXIT.
