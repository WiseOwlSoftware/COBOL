      *>--- conformance-case
      *> id: pb7693_file_status_based_item
      *> rules: [GR-12.4.5.8.4-1, GR-13.18.5.4-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7693. The FILE STATUS clause of COBOL-2002 and
      *> COBOL-2014 has no rule against a BASED item (§2002:12.3.4.7.2
      *> has SR1 and SR2, §2014:12.4.4.7.2 SR1 to SR3; SR4 is new in
      *> 2023), so the item is one, and "the data item referenced by
      *> data-name-1 is updated to contain the value of the I-O status"
      *> (§2002:12.3.4.7.3 GR1): the item its address refers to when
      *> the statement is executed (§2002:13.16.5.3 GR1).
      *> OPEN INPUT of an absent optional file is '05', into S1. READ
      *> at the end is '10', into S2, and S1 keeps its value. READ of a
      *> file not open is '47', into the last two characters of G1
      *> through the based group. CLOSE is '00', into the allocated
      *> item alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7693BI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb7693bi.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-B.
           SELECT F2 ASSIGN TO "pb7693bj.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-L.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS-B PIC XX BASED.
       01 FS-G BASED.
          05 FILLER PIC X(3).
          05 FS-L PIC XX.
       01 S1 PIC XX VALUE "??".
       01 S2 PIC XX VALUE "??".
       01 G1 PIC X(5) VALUE "abc??".
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF FS-B TO ADDRESS OF S1.
           OPEN INPUT F1.
           DISPLAY "OPEN [" S1 "][" S2 "]".
           SET ADDRESS OF FS-B TO ADDRESS OF S2.
           READ F1 AT END DISPLAY "AT END".
           DISPLAY "READ [" S1 "][" S2 "]".
           SET ADDRESS OF FS-G TO ADDRESS OF G1.
           READ F2.
           DISPLAY "GROUP [" G1 "]".
           ALLOCATE FS-B.
           CLOSE F1.
           DISPLAY "ALLOCATED [" FS-B "][" S1 "][" S2 "]".
           STOP RUN.
