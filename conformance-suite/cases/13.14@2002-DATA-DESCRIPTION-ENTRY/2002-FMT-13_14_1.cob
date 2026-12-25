      *>--- conformance-case
      *> id: 2002-FMT-13_14_1
      *> rules: [2002-FMT-13.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.14.1: clauses of the data description entry in one
      *> program: TYPEDEF STRONG, TYPE, EXTERNAL AS, GLOBAL, SAME AS,
      *> GROUP-USAGE, SIGN, SYNCHRONIZED, DEFAULT, INVALID WHEN,
      *> DESTINATION, VALIDATE-STATUS and the condition-name entry IS
      *> INVALID. The first VALIDATE finds a content error in CODE-X and
      *> a relation error in AMT, and the second none. AMT is moved to
      *> OUT-AMT in both cases: the relation error is found after the
      *> input distribution (14.8.46.3). A compiler that lacks one of
      *> the clauses refuses the program, and one that does not use it
      *> prints another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEFMT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR IS TYPEDEF STRONG.
           05  T-A PIC X(2).
           05  T-B PIC X(2).
       01  P1 TYPE T-PAIR.
       01  X-SHARED PIC X(3) IS EXTERNAL AS "DDEFMT2X".
       01  G-ITEM PIC X(3) IS GLOBAL VALUE "GLB".
       01  S-ITEM SAME AS G-ITEM.
       01  N-GRP GROUP-USAGE NATIONAL.
           05  N-A PIC N(2) VALUE N"NA".
       01  SY-ITEM PIC S9(3) SIGN LEADING SEPARATE SYNC VALUE -5.
       01  IN-REC.
           05  CODE-X PIC X DEFAULT "A".
               88  VALUE "Z" IS INVALID.
           05  AMT PIC 9(3) INVALID WHEN AMT > 500
               DESTINATION OUT-AMT.
       01  OUT-AMT PIC 9(3) VALUE 0.
       01  E-SY PIC -999.
       01  E-OUT PIC ZZ9.
       01  ST.
           05  S-CODE PIC X
               VALIDATE-STATUS IS "C" WHEN ERROR ON CONTENT FOR CODE-X.
           05  S-AMT PIC X
               VAL-STATUS IS "R" WHEN ERROR ON RELATION FOR AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQ" TO T-A IN P1
           MOVE "RS" TO T-B IN P1
           MOVE G-ITEM TO S-ITEM
           MOVE "EXT" TO X-SHARED
           MOVE SY-ITEM TO E-SY
           DISPLAY T-A IN P1 T-B IN P1 " " S-ITEM " " X-SHARED
               " " E-SY
           MOVE "Z" TO CODE-X
           MOVE 600 TO AMT
           VALIDATE IN-REC
           MOVE OUT-AMT TO E-OUT
           DISPLAY "[" S-CODE S-AMT "] " E-OUT
           MOVE "B" TO CODE-X
           MOVE 100 TO AMT
           VALIDATE IN-REC
           MOVE OUT-AMT TO E-OUT
           DISPLAY "[" S-CODE S-AMT "] " E-OUT
           STOP RUN.
