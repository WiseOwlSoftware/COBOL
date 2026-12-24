      *>--- conformance-case
      *> id: w85_pb7175_sort_merge_record_ranges
      *> rules: [1985-SR-XI.4.1.3-3, 1985-SR-XI.4.1.3-11,
      *>    1985-SR-XI.4.4.3-3]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7175): the legal form of
      *> the record-size rules of the SORT and MERGE statements, every
      *> record inside the range the rule allows.
      *>   MERGE SR3 (§1985:XI.4.1.3): "If the file referenced by
      *>     file-name-1 contains variable length records, the size of
      *>     the records contained in the files referenced by
      *>     file-name-2 and file-name-3 must not be less than the
      *>     smallest record nor greater than the largest record
      *>     described for file-name-1." The merge file SW3 describes
      *>     records of 5 to 30 characters, and the two USING files
      *>     hold records of 10, 12, 15 and 20.
      *>   MERGE SR11 (§1985:XI.4.1.3): the GIVING file MO describes
      *>     records of 5 to 30 characters, and "the size of the
      *>     records contained in the file referenced by file-name-1"
      *>     (the merge file's, 10, 12, 15 and 20) lies inside that
      *>     range.
      *>   SORT SR3 (§1985:XI.4.4.3): the same rule for the USING file
      *>     IN2 (records of 10, 12 and 20) against the sort file SW2
      *>     (5 to 30 characters).
      *> Each statement is written twice: with GIVING, whose file the
      *> program never reads back ("The implementor defines which of
      *> the fixed file attributes are validated during the execution
      *> of the OPEN statement", §1985:VII.4.3.4 GR8, so a read of a
      *> variable-length file another statement wrote is not portable),
      *> and with an OUTPUT PROCEDURE that RETURNs the records and
      *> displays their keys, in key order: the merge returns AAA, BBB,
      *> CCC and DDD, the sort AAA, BBB and CCC. The program fixes its
      *> collating sequence, ISO-SEQ (STANDARD-1), so the keys order by
      *> places the program names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW2 ASSIGN TO "p7175b.tmp".
           SELECT IN2 ASSIGN TO "p7175i2.dat" ORGANIZATION SEQUENTIAL.
           SELECT OU2 ASSIGN TO "p7175o2.dat" ORGANIZATION SEQUENTIAL.
           SELECT SW3 ASSIGN TO "p7175c.tmp".
           SELECT MA ASSIGN TO "p7175m1.dat" ORGANIZATION SEQUENTIAL.
           SELECT MB ASSIGN TO "p7175m2.dat" ORGANIZATION SEQUENTIAL.
           SELECT MO ASSIGN TO "p7175mo.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SW2
           RECORD IS VARYING IN SIZE FROM 5 TO 30 CHARACTERS.
       01  S2R.
           05  S2K PIC X(3).
           05  S2F PIC X(27).
       FD  IN2
           RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS
           DEPENDING ON L2I.
       01  I2R PIC X(20).
       FD  OU2
           RECORD IS VARYING IN SIZE FROM 5 TO 30 CHARACTERS
           DEPENDING ON L2O.
       01  O2R PIC X(30).
       SD  SW3
           RECORD IS VARYING IN SIZE FROM 5 TO 30 CHARACTERS.
       01  S3R.
           05  S3K PIC X(3).
           05  S3F PIC X(27).
       FD  MA
           RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS
           DEPENDING ON LMA.
       01  MAR PIC X(20).
       FD  MB
           RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS
           DEPENDING ON LMB.
       01  MBR PIC X(20).
       FD  MO
           RECORD IS VARYING IN SIZE FROM 5 TO 30 CHARACTERS
           DEPENDING ON L3.
       01  MOR PIC X(30).
       WORKING-STORAGE SECTION.
       01  L2I PIC 99.
       01  L2O PIC 99.
       01  LMA PIC 99.
       01  LMB PIC 99.
       01  L3  PIC 99.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IN2.
           MOVE 10 TO L2I.
           MOVE "CCC0000000" TO I2R.
           WRITE I2R.
           MOVE 20 TO L2I.
           MOVE "AAA11111111111111111" TO I2R.
           WRITE I2R.
           MOVE 12 TO L2I.
           MOVE "BBB222222222" TO I2R.
           WRITE I2R.
           CLOSE IN2.
           SORT SW2 ASCENDING KEY S2K USING IN2 GIVING OU2.
           SORT SW2 ASCENDING KEY S2K USING IN2
               OUTPUT PROCEDURE IS SHOW-SORT.
           OPEN OUTPUT MA.
           MOVE 10 TO LMA.
           MOVE "AAA0000000" TO MAR.
           WRITE MAR.
           MOVE 20 TO LMA.
           MOVE "CCC33333333333333333" TO MAR.
           WRITE MAR.
           CLOSE MA.
           OPEN OUTPUT MB.
           MOVE 12 TO LMB.
           MOVE "BBB222222222" TO MBR.
           WRITE MBR.
           MOVE 15 TO LMB.
           MOVE "DDD444444444444" TO MBR.
           WRITE MBR.
           CLOSE MB.
           MERGE SW3 ASCENDING KEY S3K USING MA MB GIVING MO.
           MERGE SW3 ASCENDING KEY S3K USING MA MB
               OUTPUT PROCEDURE IS SHOW-MERGE.
           STOP RUN.
       SHOW-SORT SECTION.
       SS-1.
           PERFORM 3 TIMES
               RETURN SW2 RECORD AT END CONTINUE END-RETURN
               DISPLAY "SORT [" S2K "]"
           END-PERFORM.
       SHOW-MERGE SECTION.
       SM-1.
           PERFORM 4 TIMES
               RETURN SW3 RECORD AT END CONTINUE END-RETURN
               DISPLAY "MERGE [" S3K "]"
           END-PERFORM.
