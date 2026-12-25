      *>--- conformance-case
      *> id: r85-sort-merge-keep-sizes-occurs-depending
      *> rules: [1985-GR-XI.4.1.4-7, 1985-GR-XI.4.1.4-11,
      *>    1985-GR-XI.4.4.4-9, 1985-GR-XI.4.4.4-12,
      *>    2002-GR-14.8.36.3-11, 2002-GR-14.8.36.3-14,
      *>    2014-GR-14.9.36.3-12, 2014-GR-14.9.36.3-15,
      *>    GR-14.9.40.4-12, GR-14.9.40.4-15, 2002-GR-14.8.23.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR9 b (MERGE: §1985:XI.4.1.4 GR7 b): the size of
      *> a record released to file-name-1 is its size when it was read
      *> from file-name-2, "regardless of the content of the data item
      *> referenced by the DEPENDING ON phrase of either a RECORD IS
      *> VARYING clause or an OCCURS clause specified in the sort-merge
      *> file description entry for file-name-1". GR12 b (MERGE: GR11 b)
      *> says the same of the records written on the GIVING file and its
      *> OCCURS clause. The later editions keep both sentences:
      *> §2023:14.9.40.4 GR12 b) and GR15 b), §2014:14.9.36.3 GR12 b) and
      *> GR15 b), §2002:14.8.36.3 GR11 b) and GR14 b).
      *> The records of SF and G are a key and a table OCCURS 1 TO 5
      *> TIMES DEPENDING ON an item, and neither file has a DEPENDING ON
      *> phrase in its RECORD clause. The records read are 2, 3 and 5
      *> characters. The object of SF's table is 5 and that of G's is 1
      *> when each statement begins. CHK reads the sizes of the file G
      *> back. Fails if a record is written with the size its OCCURS
      *> clause gives at that time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESKO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R7ESKOA".
           SELECT F2 ASSIGN TO "R7ESKOB".
           SELECT G ASSIGN TO "R7ESKOG".
           SELECT CHK ASSIGN TO "R7ESKOG".
           SELECT SF ASSIGN TO "R7ESKOW".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L1.
       01  R1 PIC X(6).
       FD  F2
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L2.
       01  R2 PIC X(6).
       FD  G
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  G-R.
           05  G-K PIC X.
           05  G-T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N-G.
       FD  CHK
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON LC.
       01  CHK-R PIC X(6).
       SD  SF
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  S-R.
           05  S-K PIC X.
           05  S-T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N-S.
       WORKING-STORAGE SECTION.
       01  L1 PIC 9.
       01  L2 PIC 9.
       01  LC PIC 9.
       01  LC-X PIC X.
       01  N-G PIC 9.
       01  N-S PIC 9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1 F2.
           MOVE 2 TO L1.
           MOVE "A1" TO R1.
           WRITE R1.
           MOVE 5 TO L1.
           MOVE "C1234" TO R1.
           WRITE R1.
           MOVE 3 TO L2.
           MOVE "B12" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           MOVE 5 TO N-S.
           MOVE 1 TO N-G.
           SORT SF ON ASCENDING KEY S-K
               USING F1 F2
               GIVING G.
           DISPLAY "SORTED".
           PERFORM SHOW-G.
           MOVE 5 TO N-S.
           MOVE 1 TO N-G.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               GIVING G.
           DISPLAY "MERGED".
           PERFORM SHOW-G.
           STOP RUN.
       SHOW-G.
           OPEN INPUT CHK.
           PERFORM SHOW-R 3 TIMES.
           READ CHK
               AT END DISPLAY "END"
               NOT AT END DISPLAY "ANOTHER RECORD".
           CLOSE CHK.
       SHOW-R.
           READ CHK AT END DISPLAY "EARLY END".
           MOVE LC TO LC-X.
           DISPLAY LC-X " " CHK-R (1:LC).
