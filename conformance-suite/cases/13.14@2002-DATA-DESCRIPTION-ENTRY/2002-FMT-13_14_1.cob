      *>--- conformance-case
      *> id: 2002-FMT-13_14_1
      *> rules: [2002-FMT-13.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.1 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           DISPLAY T-A IN P1 T-B IN P1 " " S-ITEM " " X-SHARED
               " " SY-ITEM
           MOVE "Z" TO CODE-X
           MOVE 600 TO AMT
           VALIDATE IN-REC
           DISPLAY "[" S-CODE S-AMT "] " OUT-AMT
           MOVE "B" TO CODE-X
           MOVE 100 TO AMT
           VALIDATE IN-REC
           DISPLAY "[" S-CODE S-AMT "] " OUT-AMT
           STOP RUN.
