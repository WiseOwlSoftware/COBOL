      *>--- conformance-case
      *> id: pb5197_record_contains_range_documents_1985
      *> rules: [1985-GR-VII.1.3.5-L2.4, 1985-GR-VII.3.8.4-14,
      *>    1985-GR-VII.4.4.4-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB5197 - at COBOL-85 RECORD CONTAINS integer-4 TO integer-5 bounds no WRITE; the _2002 twin states the 2002 edge.
      *>
      *> §1985:VII.1.3.5 (cite.py --check OK) gives the boundary violation '44' for a record "larger than the largest
      *> or smaller than the smallest record allowed by the RECORD IS VARYING clause" only, and §1985:VII.3.8.4 GR14
      *> (OK) says of format 3: "However, in this case, the size of each data record is completely defined in the
      *> record description entry."  The
      *> rule that makes a Format 3 range bound a WRITE is §2002:13.16.41.3 GR19, from COBOL-2002 (see the binds_2002 twin).
      *>
      *> FD FX is 3 TO 5 over records of 2, 4 and 6 bytes: all three WRITEs succeed ('00'), and the file reads the
      *> three records back, each in its own record description (§1985:VII.3.8.4 GR14). A compiler that takes the
      *> sizes from the RECORD clause cuts the record of 6 or refuses the one of 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5197A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB5197A.DAT" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FX RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  RX2 PIC X(2).
       01  RX4 PIC X(4).
       01  RX6 PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "XX" TO ST. MOVE "22" TO RX2. WRITE RX2.
           DISPLAY "WRITE 2 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "4444" TO RX4. WRITE RX4.
           DISPLAY "WRITE 4 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "666666" TO RX6. WRITE RX6.
           DISPLAY "WRITE 6 UNDER 3 TO 5 " ST.
           CLOSE FX.
           OPEN INPUT FX.
           READ FX AT END CONTINUE END-READ.
           DISPLAY "READ " ST " [" RX2 "]".
           READ FX AT END CONTINUE END-READ.
           DISPLAY "READ " ST " [" RX4 "]".
           READ FX AT END CONTINUE END-READ.
           DISPLAY "READ " ST " [" RX6 "]".
           READ FX AT END CONTINUE END-READ.
           DISPLAY "READ " ST.
           CLOSE FX.
           STOP RUN.
