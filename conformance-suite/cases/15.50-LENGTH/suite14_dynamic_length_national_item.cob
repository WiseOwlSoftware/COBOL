      *>--- conformance-case
      *> id: suite14_dynamic_length_national_item
      *> rules: [DOC-A.4.5-1, 2014-DOC-A.4.4-1, RV-15.50.4-6,
      *>    2014-RV-15.46.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:15.46.3 RV6: "If argument-1 is a dynamic-length
      *> elementary item, the current length of argument-1 in bytes is
      *> returned."
      *> For a dynamic-length elementary item LENGTH returns the current
      *> length in bytes, also when the item is national: zero before
      *> any move, then the bytes of three and of seven national
      *> characters. The number of bytes of a national character is the
      *> implementor's, so the program compares with the byte length of
      *> the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQPL18P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC N DYNAMIC LENGTH LIMIT IS 9.
       01 X PIC N(5).
       01 E PIC 9/.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH(D) TO E
           DISPLAY E
           MOVE N"ABC" TO D
           MOVE FUNCTION LENGTH(D) TO N
           IF N = FUNCTION BYTE-LENGTH(N"ABC")
               DISPLAY "THREE IN BYTES"
           END-IF
           MOVE N"ABCDEFG" TO D
           MOVE FUNCTION LENGTH(D) TO N
           IF N = FUNCTION BYTE-LENGTH(N"ABCDEFG")
               DISPLAY "SEVEN IN BYTES"
           END-IF
           MOVE D TO X
           IF X = N"ABCDE" DISPLAY "TRUNCATED" END-IF
           STOP RUN.
