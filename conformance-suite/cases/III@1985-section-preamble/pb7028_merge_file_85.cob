      *>--- conformance-case
      *> id: pb7028_merge_file_85
      *> rules: [1985-GR-III.2-p171]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:III.2 p171 (cite.py: OK): "Merge File. A
      *> collection of records to be merged by a MERGE statement. The
      *> merge file is created and can be used only by the merge
      *> function."
      *> The merge file MF is described by an SD entry and is never
      *> opened: the MERGE statement creates it, merges the records of
      *> the two input files F1 and F2 on the ascending numeric key MK,
      *> and hands them one at a time to the output procedure, whose
      *> RETURN statement is the only access to MF (§1985:XI.4.1.4 GR8,
      *> cite.py: OK: "the records that are made available one at a time
      *> by the RETURN statement in merged order from the file
      *> referenced by file-name-1").
      *> Derivation: F1 holds 1A, 3C, 5E and F2 holds 2B, 3X, 4D, each
      *> in ascending key order. The merged order is 1A, 2B, then the
      *> two records with key 3: "Follows the order of the associated
      *> input files as specified in the MERGE statement"
      *> (§1985:XI.4.1.4 GR4, cite.py: OK), so 3C (F1 listed first)
      *> before 3X, then 4D, 5E. The output procedure shows each record,
      *> then DONE. How it can fail: a compiler that requires OPEN of
      *> the SD file, merges out of key order, or returns the equal-key
      *> records of the later file first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028MRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO M1FILE.
           SELECT F2 ASSIGN TO M2FILE.
           SELECT MF ASSIGN TO MWORK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-R PIC X(2).
       FD  F2.
       01  F2-R PIC X(2).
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
           MOVE "3C" TO F1-R.
           WRITE F1-R.
           MOVE "5E" TO F1-R.
           WRITE F1-R.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "2B" TO F2-R.
           WRITE F2-R.
           MOVE "3X" TO F2-R.
           WRITE F2-R.
           MOVE "4D" TO F2-R.
           WRITE F2-R.
           CLOSE F2.
           MERGE MF ON ASCENDING KEY MK
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-PARA.
           DISPLAY "DONE".
           STOP RUN.
       SHOW-PARA SECTION.
       SHOW-1.
           RETURN MF AT END GO TO SHOW-EXIT.
           DISPLAY MF-R.
           GO TO SHOW-1.
       SHOW-EXIT.
           EXIT.
