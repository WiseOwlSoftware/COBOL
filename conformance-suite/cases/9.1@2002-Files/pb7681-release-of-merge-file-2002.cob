      *>--- conformance-case
      *> id: pb7681-release-of-merge-file-2002
      *> rules: [2002-SR-9.1.17-p2, SR-9.1.20-p2, 2014-SR-9.1.17-p2,
      *>    1985-SR-XI.4.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb7681-release-of-merge-file-2002-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7681. §2002:9.1.17 p2: "The only statements that may
      *> reference a merge file are the RETURN and MERGE statements."
      *> MRG-FILE is named by a MERGE statement and by no SORT; OUT-PROC
      *> releases its record. §2014:9.1.17 and §2023:9.1.20 print the
      *> same sentence. Fails if a merge file's RELEASE compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7681R.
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
           MERGE MRG-FILE ON ASCENDING KEY MRG-REC
               USING IN-A IN-B
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           RETURN MRG-FILE AT END CONTINUE END-RETURN
<<         RELEASE MRG-REC.
