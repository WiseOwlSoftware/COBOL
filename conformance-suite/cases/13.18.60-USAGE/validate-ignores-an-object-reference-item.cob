      *>--- conformance-case
      *> id: validate-ignores-an-object-reference-item
      *> rules: [2002-GR-13.16.58.3-3, 2014-GR-13.18.60.3-3,
      *>    GR-13.18.60.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR3 (§2014:13.18.60.3 GR3, §2023:13.18.60.4
      *> GR3): a data item of usage object reference is ignored by the
      *> VALIDATE statement.
      *> V has an object reference item, which is null, between two
      *> items of usage display. The first statement finds no error, so
      *> no exception condition exists. In the second one B holds a
      *> letter: B alone is in error and the condition exists.
      *> A compiler that checks the object reference item reports an
      *> error, or an exception condition, for the first statement.
       >>TURN EC-VALIDATE-FORMAT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  A PIC 9.
           05  O USAGE OBJECT REFERENCE.
           05  B PIC X CLASS IS NUMERIC.
       01  V TYPE T.
       01  MA PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A OF V
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR A OF V.
       01  MB PIC X VALIDATE-STATUS "E" WHEN ERROR FOR B OF V
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR B OF V.
       PROCEDURE DIVISION.
       MAIN-P.
           SET O OF V TO NULL
           MOVE 1 TO A OF V
           MOVE "2" TO B OF V
           MOVE "**" TO MA MB
           VALIDATE V
           DISPLAY "1 [" MA MB "] " FUNCTION EXCEPTION-STATUS "."
           MOVE "Q" TO B OF V
           MOVE "**" TO MA MB
           VALIDATE V
           DISPLAY "2 [" MA MB "]"
           STOP RUN.
