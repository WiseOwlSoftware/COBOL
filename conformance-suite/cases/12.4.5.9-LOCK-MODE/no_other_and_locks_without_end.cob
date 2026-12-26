      *>--- conformance-case
      *> id: no_other_and_locks_without_end
      *> rules: [2002-GR-12.3.4.8.3-3, 2014-GR-12.4.4.8.3-3,
      *>    GR-12.4.5.9.4-3, 2002-GR-9.1.14-1, 2014-GR-9.1.14-1,
      *>    GR-9.1.15-1]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR3: "If a physical file is open in the
      *> sharing with no other mode, the LOCK MODE clause has no
      *> effect."
      *> A connector may hold a number of locks the implementor
      *> specifies, and a statement that asks for one more is
      *> unsuccessful (GR7). The program reads 900 records WITH LOCK
      *> through a connector of multiple record locking and releases
      *> none. The file is open with no other, so no lock is obtained
      *> and each READ is successful. A compiler that sets the locks
      *> comes to its limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOOTHLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "NOOTHLK.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K
               FILE STATUS IS ST
               SHARING WITH NO OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC 9(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       01 ST PIC XX.
       01 GOOD PIC 9(4) VALUE 0.
       01 GOOD-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 900
               MOVE K TO R
               WRITE R INVALID KEY DISPLAY "WRITE " ST END-WRITE
           END-PERFORM
           CLOSE F
           OPEN I-O F
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 900
               READ F WITH LOCK
                   INVALID KEY DISPLAY "READ " ST
                   NOT INVALID KEY
                       IF ST = "00" AND R = K ADD 1 TO GOOD END-IF
               END-READ
           END-PERFORM
           CLOSE F
           MOVE GOOD TO GOOD-E
           DISPLAY "READ " GOOD-E
           STOP RUN.
