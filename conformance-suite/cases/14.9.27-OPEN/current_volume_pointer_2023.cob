      *>--- conformance-case
      *> id: current_volume_pointer_2023
      *> rules: [GR-14.9.27.4-19, GR-14.9.6.4-3, GR-9.1.10-p1,
      *>    GR-9.1.9-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-28, A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR19: OPEN INPUT and OPEN I-O set the current
      *> volume pointer to the first or only unit, OPEN EXTEND to the
      *> last or only one.
      *> §2023:9.1.10: the pointer specifies "the current physical
      *> volume of a sequential file", and its status "is affected by
      *> the CLOSE, OPEN, READ, and WRITE statements."
      *> CLOSE F UNIT for the output file swaps to a new unit where the
      *> medium has units (§2023:14.9.6.4 GR3 e, f) and gives status 07
      *> and changes nothing where it has none. So on each medium AAAA
      *> is on the first unit, and BBBB and CCCC follow it: after OPEN
      *> INPUT and OPEN I-O the first READ gives AAAA, the READ after
      *> CLOSE UNIT gives BBBB, from the next unit where there is one
      *> (§2023:14.9.6.4 GR3 e), and the whole file is AAAA, BBBB,
      *> CCCC.
      *> Fails if an OPEN sets the pointer to another unit: the first
      *> READ does not give AAAA, or CCCC is not the last record. Fails
      *> if CLOSE UNIT does not affect it where there are units: the
      *> READ after it gives AAAA again or no record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURVOLP23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "VOLPTR.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           WRITE R FROM "AAAA".
           PERFORM CLOSE-A-UNIT.
           WRITE R FROM "BBBB".
           CLOSE F.
           OPEN EXTEND F.
           WRITE R FROM "CCCC".
           CLOSE F.
           OPEN INPUT F.
           PERFORM FIRST-UNIT-THEN-NEXT.
           CLOSE F.
           OPEN I-O F.
           PERFORM FIRST-UNIT-THEN-NEXT.
           CLOSE F.
           OPEN INPUT F.
           PERFORM READ-ONE UNTIL EOF-SW = "Y".
           CLOSE F.
           STOP RUN.
       FIRST-UNIT-THEN-NEXT.
           PERFORM READ-ONE.
           PERFORM CLOSE-A-UNIT.
           PERFORM READ-ONE.
       CLOSE-A-UNIT.
           CLOSE F UNIT.
           IF ST = "00" OR ST = "07"
               DISPLAY "UNIT CLOSED"
           ELSE
               DISPLAY "CLOSE UNIT STATUS " ST
           END-IF.
       READ-ONE.
           READ F
               AT END
                   DISPLAY "AT END"
                   MOVE "Y" TO EOF-SW
               NOT AT END
                   DISPLAY "READ " R
           END-READ.
