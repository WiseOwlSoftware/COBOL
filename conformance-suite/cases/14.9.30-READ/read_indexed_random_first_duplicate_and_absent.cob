*>--- conformance-case
*> id: read_indexed_random_first_duplicate_and_absent
*> rules: [GR-14.9.30.4-32, GR-14.9.30.4-30, GR-14.9.30.4-31]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
      *> 14.9.30.4 GR32: a random READ by an alternate key makes available "the first record in a sequence of duplicates
      *> that was released to the operating environment"; "If no record is so identified, the invalid key condition exists
      *> and execution of the READ statement is unsuccessful." Released under B: 1, 2, then 3 (a REWRITE that changes A to
      *> B is released last), so READ KEY AK => 1B, and NEXT under the same key of reference (GR30) => 2B, 3B.
      *> AK = X is absent => INVALID KEY, 23, NOT INVALID KEY not taken; the next sequential READ => 46 (GR21).
      *> Without KEY the prime key is the key of reference (GR31) => 2B, then NEXT => 3B; RK = 9 is absent => 23.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFSTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdfstdup.dat" ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY RK
               ALTERNATE RECORD KEY AK WITH DUPLICATES FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          02 RK PIC X.
          02 AK PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "3A" TO FR WRITE FR
           MOVE "1B" TO FR WRITE FR
           MOVE "2B" TO FR WRITE FR
           CLOSE F
           OPEN I-O F
           MOVE "3B" TO FR REWRITE FR
           MOVE "B" TO AK
           READ F KEY IS AK INVALID KEY DISPLAY "INVALID" NOT INVALID KEY DISPLAY "A1 " FR END-READ
           READ F NEXT RECORD AT END DISPLAY "AT-END" NOT AT END DISPLAY "A2 " FR END-READ
           READ F NEXT RECORD AT END DISPLAY "AT-END" NOT AT END DISPLAY "A3 " FR END-READ
           MOVE "X" TO AK
           READ F KEY IS AK INVALID KEY DISPLAY "A4 " FS NOT INVALID KEY DISPLAY "FOUND" END-READ
           READ F NEXT RECORD AT END DISPLAY "AT-END" END-READ
           DISPLAY "A5 " FS
           MOVE "2" TO RK
           READ F INVALID KEY DISPLAY "INVALID" NOT INVALID KEY DISPLAY "P1 " FR END-READ
           READ F NEXT RECORD AT END DISPLAY "AT-END" NOT AT END DISPLAY "P2 " FR END-READ
           MOVE "9" TO RK
           READ F INVALID KEY DISPLAY "P3 " FS NOT INVALID KEY DISPLAY "FOUND" END-READ
           CLOSE F
           STOP RUN.
