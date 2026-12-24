*>--- conformance-case
*> id: pb8110_returning_into_slice
*> rules: [2002-SR-14.7.2.1-p1, 2014-SR-14.8.2.1-p1, 2002-SR-14.7.2.2-L3.2, 2002-SR-14.7.2.2-L3.3, 2014-SR-14.8.2.2-L3.2,
*>     2014-SR-14.8.2.2-L3.3, GR-14.8.3.3-L3.2, GR-14.8.3.3-L3.3, 2014-SR-14.9.22.2-5, SR-14.9.23.3-5, SR-14.9.4.3-25]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
      *> kb/Work PB8110 - the receiving item of a RETURNING phrase that is reference-modified is the slice, not the
      *> item it windows. 8.4.3.3.4 GR5: "Reference modification creates a unique data item that is a subset of the data
      *> item referenced by identifier-1" (cite.py --check "§2023:8.4.3.3.4 GR5" -> OK), GR6: "The unique data item is
      *> considered to be an elementary data item without the JUSTIFIED clause" (OK §2023:8.4.3.3.4 GR6).
      *> 14.8.3.2: opposite an alphanumeric group "the corresponding returning item shall be an alphanumeric group item
      *> or an elementary item of category alphanumeric, and the receiving operand shall be of the same length as the
      *> sending operand" (OK §2023:14.8.3.2; the same sentence is §2002:14.7.2.1 and §2014:14.8.2.1). 14.8.3.3
      *> "Additionally" 2) and 3): "A bit group item matches an elementary boolean data item of usage bit described with
      *> the same number of boolean positions" and "A national group item matches an elementary data item of usage
      *> national described with the same number of national character positions" (OK §2023:14.8.3.3).
      *> So every slice below, of the length of the group returned into it, conforms, and the result is placed into it
      *> (14.9.23.4 GR8): the positions outside the slice keep their characters.
      *> A leg fails if the compiler measures the whole item (Y8 has 8 characters, the result 4) and refuses the program,
      *> or if a store reaches a position outside its slice.
      *> DERIVATION:
      *>   T1  GG "grp4" into Y8(1:4) of "ABCDEFGH"               -> grp4EFGH
      *>   T2  GG into Y8(5:), the four positions to the right end -> ABCDgrp4
      *>   T3  GG into a slice of an alphanumeric group, YG(3:4)   -> ABgrp4GH
      *>   T4  GB, a bit group B"10100101", into B16(9:8)          -> 0000000010100101
      *>   T5  GN, a national group N"natl", into N8(3:4)          -> ABnatlGH
      *>   U1  GG through a universal reference into Y8(3:4)       -> ABgrp4GH
      *>   U2  the same, the slice Y8(K:N) with K = 2, N = 4       -> Agrp4FGH
      *>   N1  a contained program AS NESTED returning a group, "nst4", into Y8(4:4) -> ABCnst4H
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8110A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C8110A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C8110A.
       01 U USAGE OBJECT REFERENCE.
       01 Y8 PIC X(8).
       01 YG.
          05 YG1 PIC X(5) VALUE "ABCDE".
          05 YG2 PIC X(3) VALUE "FGH".
       01 BG.
          05 B16 PIC 1(16) USAGE BIT VALUE B"0000000000000000".
       01 N8 PIC N(8) USAGE NATIONAL VALUE N"ABCDEFGH".
       01 K PIC 9 VALUE 2.
       01 N PIC 9 VALUE 4.
       01  B16-E PIC X(16).
       01  N8-E PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C8110A "NEW" RETURNING O
           SET U TO O
           MOVE "ABCDEFGH" TO Y8
           INVOKE O "GG" RETURNING Y8(1:4)
           DISPLAY "T1 " Y8
           MOVE "ABCDEFGH" TO Y8
           INVOKE O "GG" RETURNING Y8(5:)
           DISPLAY "T2 " Y8
           INVOKE O "GG" RETURNING YG(3:4)
           DISPLAY "T3 " YG
           INVOKE O "GB" RETURNING B16(9:8)
           MOVE B16 TO B16-E
           DISPLAY "T4 " B16-E
           INVOKE O "GN" RETURNING N8(3:4)
           IF N8 = N"ABnatlGH"
               MOVE "ABnatlGH" TO N8-E
           ELSE
               MOVE ALL "?" TO N8-E
           END-IF
           DISPLAY "T5 " N8-E
           MOVE "ABCDEFGH" TO Y8
           INVOKE U "GG" RETURNING Y8(3:4)
           DISPLAY "U1 " Y8
           MOVE "ABCDEFGH" TO Y8
           INVOKE U "GG" RETURNING Y8(K:N)
           DISPLAY "U2 " Y8
           MOVE "ABCDEFGH" TO Y8
           CALL "N8110A" AS NESTED RETURNING Y8(4:4)
           DISPLAY "N1 " Y8
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N8110A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "nst4" TO L
           GOBACK.
       END PROGRAM N8110A.
       END PROGRAM P8110A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C8110A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "grp4" TO L.
       END METHOD GG.
       METHOD-ID. GB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L GROUP-USAGE BIT.
          05 L1 PIC 1(8).
       PROCEDURE DIVISION RETURNING L.
           MOVE B"10100101" TO L1.
       END METHOD GB.
       METHOD-ID. GN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L GROUP-USAGE NATIONAL.
          05 L1 PIC N(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE N"natl" TO L1.
       END METHOD GN.
       END OBJECT.
       END CLASS C8110A.
