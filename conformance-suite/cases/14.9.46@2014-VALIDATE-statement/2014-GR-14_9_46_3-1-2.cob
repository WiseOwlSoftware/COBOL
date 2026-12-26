      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-1-2
      *> rules: [2014-GR-14.9.46.3-1, 2002-GR-14.8.46.3-1,
      *>    GR-14.9.50.4-1, 2002-GR-13.16.16.3-1, 2014-GR-13.18.17.3-1,
      *>    GR-13.18.17.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:14.9.46.3 GR1 (§2002:14.8.46.3 GR1, §2023:14.9.50.4
      *> GR1): of a group described with GROUP-USAGE and subordinate to
      *> the operand, "format validation is performed on each
      *> elementary item within the bit group or national group", and
      *> the DEFAULT, DESTINATION and VALUE clauses apply to the group
      *> on which they are written.
      *> 1  NG is all spaces: N2, PIC 9(2), is invalid on format (F),
      *>    and the default value ZZ77 of the group goes to O1
      *>    (§2014:13.18.17.3 GR1 c)). BG is the value its INVALID
      *>    condition-name names: invalid on content (C).
      *> 2  NG is valid on format, and its value is not the VALID one:
      *>    C. BG is valid: V.
      *> 3  N2 holds 1X: F. NG is not all spaces, so O1 gets its
      *>    content. The first character of S tells F from C.
      *> O1 is compared inside the program: how a national item is
      *> displayed is the implementor's.
      *> Fails if a national group is validated as one elementary item
      *> (3 gives C), or if a clause of a group is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1   PIC N(4) VALUE N"....".
       01  OB   PIC 1(4) VALUE B"0000".
       01  OBE  PIC X(4).
       01  REC.
           05  NG GROUP-USAGE NATIONAL DEFAULT N"ZZ77"
                  DESTINATION IS O1.
               88  VALUE N"ZZ77" VALID.
               10  N1 PIC N(2).
               10  N2 PIC 9(2).
           05  BG GROUP-USAGE BIT DESTINATION IS OB.
               88  VALUE B"1010" INVALID.
               10  B1 PIC 1(2).
               10  B2 PIC 1(2).
           05  FILLER PIC X.
       01  S.
           05  S1 PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR NG
                        VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR NG
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR NG.
           05  S2 PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR BG
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR BG.
       PROCEDURE DIVISION.
       M1.
           MOVE ALL N" " TO NG
           MOVE B"1010" TO BG
           VALIDATE REC
           MOVE OB TO OBE
           IF O1 = N"ZZ77" DISPLAY "O1 IS ZZ77"
           ELSE DISPLAY "O1 IS ANOTHER" END-IF
           DISPLAY "1 [" OBE "][" S "]"
           MOVE N"AB12" TO NG
           MOVE B"0110" TO BG
           VALIDATE REC
           MOVE OB TO OBE
           IF O1 = N"AB12" DISPLAY "O1 IS AB12"
           ELSE DISPLAY "O1 IS ANOTHER" END-IF
           DISPLAY "2 [" OBE "][" S "]"
           MOVE N"AB1X" TO NG
           VALIDATE REC
           IF O1 = N"AB1X" DISPLAY "O1 IS AB1X"
           ELSE DISPLAY "O1 IS ANOTHER" END-IF
           DISPLAY "3 [" S "]"
           STOP RUN.
