      *>--- conformance-case
      *> id: suite85_record_delimiter_in_the_entry
      *> rules: [1985-FMT-VII.2.3.2]
      *> accept: [85]
      *> requires: [A.3-26]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.2: a file control entry may have a RECORD
      *> DELIMITER clause with an implementor-name. The harness gives
      *> a name of the compiler. The records of 3 and 5 characters are
      *> written and read back: "Any method used will not be reflected
      *> in the record area or the record size used within the
      *> program" (§1985:VII.2.8.4 GR1).
      *> The other operand, STANDARD-1, is for a magnetic tape file
      *> (§1985:VII.2.8.3 SR2), so no portable program has it.
      *> A compiler that does not have the clause in the entry does
      *> not translate the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85RDB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N ASSIGN TO "s85rdb.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS SUITE-RECORD-DELIMITER.
       DATA DIVISION.
       FILE SECTION.
       FD  N RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON N-LEN.
       01  N-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  N-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N.
           MOVE "ABC" TO N-REC.
           MOVE 3 TO N-LEN.
           WRITE N-REC.
           MOVE "DEFGH" TO N-REC.
           MOVE 5 TO N-LEN.
           WRITE N-REC.
           CLOSE N.
           OPEN INPUT N.
           READ N AT END DISPLAY "NO RECORD".
           DISPLAY "[" N-REC (1:N-LEN) "]".
           READ N AT END DISPLAY "NO RECORD".
           DISPLAY "[" N-REC (1:N-LEN) "]".
           CLOSE N.
           STOP RUN.
