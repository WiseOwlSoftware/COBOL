      *>--- conformance-case
      *> id: pb7952_content_slice_of_numeric
      *> rules: [1985-FMT-X.5.2.2, 1985-SR-X.5.2.3-3,
      *>    1985-SR-IV.4.3.8.4.3-3, 1985-GR-IV.4.3.8.4.4-2,
      *>    1985-GR-IV.4.3.8.4.4-5, 2002-FMT-14.8.4.1,
      *>    FMT-14.9.4.2, GR-8.4.3.3.4-2, GR-8.4.3.3.4-6,
      *>    2002-GR-8.4.2.3.3-2, 2002-GR-8.4.2.3.3-6,
      *>    2014-GR-8.4.2.3.3-2, 2014-GR-8.4.2.3.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.3 SR3: reference modification "is allowed
      *> anywhere an identifier referencing an alphanumeric data item is
      *> permitted", and an argument of the CALL statement is such an
      *> identifier (§1985:X.5.2.3 SR3). A numeric or edited item is
      *> operated upon "as if it were redefined as an alphanumeric data
      *> item" (§1985:IV.4.3.8.4.4 GR2; §2023:8.4.3.3.4 GR2), so the
      *> called program receives the characters, and BY CONTENT leaves
      *> the item as it was. NM is native, NR is redefined, NT is a
      *> table element, SS holds its sign in the first position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7952M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NM PIC 9(8) VALUE 12345678.
       01  NR PIC 9(8) VALUE 12345678.
       01  NX REDEFINES NR PIC X(8).
       01  TB.
           05  NT PIC 9(6)V99 OCCURS 2.
       01  SS PIC S9(3)V9 SIGN IS LEADING SEPARATE VALUE -12.5.
       01  ED PIC ZZ9.99.
       01  I PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 876543.21 TO NT (2).
           MOVE 12.5 TO ED.
           CALL "PB7952S" USING BY CONTENT NM (3:2).
           CALL "PB7952S" USING BY CONTENT NM (I:2).
           CALL "PB7952S" USING BY REFERENCE NM (7:2).
           CALL "PB7952S" USING BY CONTENT NR (3:2).
           CALL "PB7952S" USING BY CONTENT NT (2) (I:2).
           CALL "PB7952S" USING BY CONTENT SS (1:2).
           CALL "PB7952S" USING BY CONTENT ED (3:2).
           IF NM = 12345699 AND NR = 12345678
               AND NT (2) = 876543.21 AND SS = -12.5
               DISPLAY "KEPT"
           ELSE
               DISPLAY "CHANGED".
           STOP RUN.
       END PROGRAM PB7952M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7952S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(2).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY "[" L "]".
           MOVE "99" TO L.
           EXIT PROGRAM.
       END PROGRAM PB7952S.
