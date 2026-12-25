      *>--- conformance-case
      *> id: pb7681-release-of-merge-file-2002-control
      *> rules: [2002-SR-9.1.17-p2, SR-9.1.20-p2, 2014-SR-9.1.17-p2,
      *>    1985-SR-XI.4.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb7681-release-of-merge-file-2002:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7681RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-A ASSIGN TO "P7681A".
           SELECT IN-B ASSIGN TO "P7681B".
           SELECT MRG-FILE ASSIGN TO "P7681W".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-A.
       01  REC-A PIC X(3).
       FD  IN-B.
       01  REC-B PIC X(3).
       SD  MRG-FILE.
       01  MRG-REC PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-A IN-B
           CLOSE IN-A IN-B
           MERGE MRG-FILE ON ASCENDING KEY MRG-REC
               USING IN-A IN-B
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           RETURN MRG-FILE AT END CONTINUE END-RETURN
           CONTINUE.
