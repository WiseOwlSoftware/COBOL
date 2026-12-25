      *>--- conformance-case
      *> id: validate_status_moves_with_conversion
      *> rules: [GR-13.18.62.4-4, 2014-GR-13.18.62.3-4,
      *>    2002-GR-13.16.60.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.4 GR4 (§2002:13.16.60.3 GR4 and
      *> §2014:13.18.62.3 GR4 say the same): "The ERROR and NO ERROR
      *> phrases take effect by executing an implicit MOVE statement in
      *> which literal-1 or the current content of the data item
      *> referenced by identifier-1 is the sending operand and the data
      *> item that is the subject of the entry is the receiving
      *> operand."
      *> A is invalid on format, B is valid. As by MOVE, 2.5 is edited
      *> to " 2.50" in S1, 7 to " 7" in S2, and "AB" stands at the
      *> right end of S3, which is JUSTIFIED; the NO ERROR phrase edits
      *> 2.5 to " 2" in S4. Fails if the characters of the sending
      *> operand are stored without the conversion, editing or
      *> justification of a MOVE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52VSMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC 9.
           05  B PIC 9.
       01  N PIC 9V9 VALUE 2.5.
       01  S1 PIC Z9.99 VALIDATE-STATUS N WHEN ERROR FOR A.
       01  S2 PIC ZZ9 VALIDATE-STATUS 7 WHEN ERROR FOR A.
       01  S3 PIC X(4) JUSTIFIED RIGHT
           VALIDATE-STATUS "AB" WHEN ERROR FOR A.
       01  S4 PIC ZZ9 VALIDATE-STATUS N WHEN NO ERROR FOR B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "X1" TO R
           VALIDATE R
           DISPLAY "[" S1 "]"
           DISPLAY "[" S2 "]"
           DISPLAY "[" S3 "]"
           DISPLAY "[" S4 "]"
           STOP RUN.
