      *>--- conformance-case
      *> id: write_sequential_with_lock_sets_the_record_lock
      *> rules: [GR-14.9.51.4-11, 2014-GR-14.9.47.3-9,
      *>    2002-GR-14.8.47.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-34, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR11 (§2014:14.9.47.3 GR9 and §2002:14.8.47.3
      *> GR8 likewise): with the WITH LOCK phrase "the record lock
      *> associated with the record written is set when the execution
      *> of the WRITE statement is successful."
      *> The file is sequential and holds ONE. F1 has it open in the
      *> extend mode and F2 in the input mode. F1 writes TWO without
      *> the phrase, and F2 reads it. F1 writes THREE WITH LOCK, and F2
      *> is refused it, status 51; the file position indicator is then
      *> unchanged (§2023:14.9.30.4 GR10), so after F1 has released its
      *> lock the next READ gives THREE. BLOCK CONTAINS 1 RECORDS keeps
      *> the records in physical blocks of their own.
      *> Fails when the WRITE of a sequential file ignores the phrase
      *> (00 for the first READ of THREE) or locks each record it
      *> writes (51 for TWO).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKWRITS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "lkwrits.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "lkwrits.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 BLOCK CONTAINS 1 RECORDS.
       01  R1 PIC X(5).
       FD  F2 BLOCK CONTAINS 1 RECORDS.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN EXTEND F1
           OPEN INPUT F2
           DISPLAY "OPEN " S1 " " S2
           MOVE "TWO" TO R1
           WRITE R1
           DISPLAY "WRITE           " S1
           READ F2 AT END DISPLAY "END 1" END-READ
           DISPLAY "READ " S2 " " R2
           READ F2 AT END DISPLAY "END 2" END-READ
           DISPLAY "READ " S2 " " R2
           MOVE "THREE" TO R1
           WRITE R1 WITH LOCK
           DISPLAY "WRITE WITH LOCK " S1
           READ F2 AT END DISPLAY "END 3" END-READ
           DISPLAY "READ " S2
           UNLOCK F1 RECORDS
           MOVE SPACES TO R2
           READ F2 AT END DISPLAY "END 4" END-READ
           DISPLAY "READ " S2 " " R2
           CLOSE F1 F2
           STOP RUN.
