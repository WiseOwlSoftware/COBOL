      *>--- conformance-case
      *> id: suite02_index_data_items_as_arguments
      *> rules: [2002-SR-13.16.58.2-9, 2014-SR-13.18.60.2-10,
      *>    SR-13.18.60.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR9 (§2014:13.18.60.2 SR10,
      *> §2023:13.18.60.3 SR10): an index data item may be referenced
      *> in the USING phrase of a procedure division header, in the
      *> USING phrase of a CALL or INVOKE statement, and as an
      *> argument of an inline method invocation. A1 and A2 hold
      *> the index of the second element and B that of the third,
      *> and the method compares its two arguments. A compiler that
      *> refuses one of the places fails, and one that passes
      *> another value prints the other word.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02IDK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. COMPARES.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-1 USAGE INDEX.
       01  L-2 USAGE INDEX.
       01  L-R PIC X(5).
       PROCEDURE DIVISION USING L-1 L-2 RETURNING L-R.
       M-P.
           IF L-1 = L-2
               MOVE "SAME" TO L-R
           ELSE
               MOVE "OTHER" TO L-R
           END-IF
           GOBACK.
       END METHOD COMPARES.
       END FACTORY.
       END CLASS S02IDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IDA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02IDK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 INDEXED BY X.
       01  A1 USAGE INDEX.
       01  A2 USAGE INDEX.
       01  B  USAGE INDEX.
       01  W  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           SET X TO 2
           SET A1 TO X
           SET A2 TO X
           SET X TO 3
           SET B TO X
           INVOKE S02IDK "COMPARES" USING A1 A2 RETURNING W
           DISPLAY "INVOKE " W
           INVOKE S02IDK "COMPARES" USING A1 B RETURNING W
           DISPLAY "INVOKE " W
           MOVE S02IDK :: "COMPARES" (A1, A2) TO W
           DISPLAY "INLINE " W
           MOVE S02IDK :: "COMPARES" (B, A2) TO W
           DISPLAY "INLINE " W
           CALL "S02IDC" USING A1 A2 B
           STOP RUN.
       END PROGRAM S02IDA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IDC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-1 USAGE INDEX.
       01  L-2 USAGE INDEX.
       01  L-3 USAGE INDEX.
       PROCEDURE DIVISION USING L-1 L-2 L-3.
       C-P.
           IF L-1 = L-2 AND L-1 NOT = L-3
               DISPLAY "CALL AS IN THE CALLER"
           ELSE
               DISPLAY "CALL OTHER VALUES"
           END-IF
           GOBACK.
       END PROGRAM S02IDC.
