      *>--- conformance-case
      *> id: pb7993_object_operands_left_to_right
      *> rules: [GR-14.6.4-7, GR-8.4.3.4.4-1, GR-8.4.3.9.4-1,
      *>    GR-14.9.23.4-7, 2014-GR-14.6.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4), the last
      *> paragraph: "... the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement."
      *> An object property and an inline method invocation are
      *> identifiers whose value comes from a method: §2023:8.4.3.9.4
      *> GR1, "as though the associated get property method were
      *> invoked", and §2023:8.4.3.4.4 GR1.
      *> The get method of P, and the methods MG and MK, store "zzzz"
      *> into the external item X and 2 into the external item N. P
      *> and MG return "1", MK returns "k". Before each statement X is
      *> "aaaa" and N is 4.
      *> DERIVATION. An operand to the left of the property or of the
      *> invocation has the values aaaa and 04, one to its right zzzz
      *> and 02. NXT OF A references A itself, so NXT OF A :: "MG" runs
      *> MG on that object: §2023:8.4.3.1.4 GR1 applies OF (d) before
      *> the invocation operator (e), wherever the operand stands in
      *> the list, an argument of a function included. The character
      *> that TE (P OF A + 1) selects is TE (2), "2". INVOKE passes
      *> aaaa and 04 as contents (§2023:14.9.23.4 GR7) and MS shows
      *> them; ORD-MIN of aaaa, k and zzzz is 1.
      *> WHY IT CAN FAIL. A method that runs before the operands to
      *> its left are read gives zzzz and 02 there; an invocation that
      *> runs before its own receiver's get method is invoked on a
      *> null reference (kb/Work PB7993).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE "1" TO RES
           GOBACK.
       END FUNCTION P7993M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993OBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7993C
           FUNCTION P7993M
           PROPERTY P
           PROPERTY NXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       01 NX REDEFINES N PIC XX.
       01 A USAGE OBJECT REFERENCE P7993C.
       01 TT PIC X(5) VALUE "12345".
       01 T REDEFINES TT.
          05 TE PIC X OCCURS 5.
       01 S PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P7993C "NEW" RETURNING A
           SET NXT OF A TO A
           PERFORM INI
           DISPLAY "PROPERTY " X NX P OF A X NX
           PERFORM INI
           DISPLAY "FIRST " P OF A X NX
           PERFORM INI
           DISPLAY "INLINE " X A :: "MG" X NX
           PERFORM INI
           DISPLAY "CHAIN " X NXT OF A :: "MG" X
           PERFORM INI
           DISPLAY "SUBSCRIPT " X TE (N) TE (P OF A + 1) TE (N) X
           PERFORM INI
           MOVE SPACES TO S
           STRING X N P OF A X DELIMITED BY SIZE INTO S
           DISPLAY "STRING " S (1:11) "."
           PERFORM INI
           INVOKE A "MS" USING BY CONTENT X BY CONTENT N
               BY CONTENT FUNCTION P7993M
           PERFORM INI
           IF X = "aaaa" AND P OF A = 1 AND X = "zzzz"
               DISPLAY "CONDITIONS OK"
             ELSE DISPLAY "CONDITIONS WRONG" END-IF
           PERFORM INI
           IF N = P OF A + 3 DISPLAY "RELATION OK"
             ELSE DISPLAY "RELATION WRONG" END-IF
           PERFORM INI
           IF FUNCTION ORD-MIN (X NXT OF A :: "MK" X) = 1
               DISPLAY "ARGUMENT OK"
             ELSE DISPLAY "ARGUMENT WRONG" END-IF
           STOP RUN.
       INI.
           MOVE "aaaa" TO X
           MOVE 4 TO N.
       END PROGRAM P7993OBJ.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7993C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7993C
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 N PIC 9(2) EXTERNAL.
       01 NXT USAGE OBJECT REFERENCE P7993C PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE 1 TO LK-R.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. MG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X.
       PROCEDURE DIVISION RETURNING LK-R.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE "1" TO LK-R.
       END METHOD MG.
       IDENTIFICATION DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X.
       PROCEDURE DIVISION RETURNING LK-R.
       M-P.
           MOVE "zzzz" TO X
           MOVE 2 TO N
           MOVE "k" TO LK-R.
       END METHOD MK.
       IDENTIFICATION DIVISION.
       METHOD-ID. MS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(4).
       01 P2 PIC 9(2).
       01 P2X REDEFINES P2 PIC XX.
       01 P3 PIC X.
       PROCEDURE DIVISION USING P1 P2 P3.
       M-P.
           DISPLAY "INVOKE " P1 P2X P3.
       END METHOD MS.
       END OBJECT.
       END CLASS P7993C.
