      *>--- conformance-case
      *> id: pb8127_default_read_in_clause_functions
      *> rules: [GR-13.18.17.4-1, 2002-GR-13.16.16.3-1,
      *>    2014-GR-13.18.17.3-1, GR-14.9.50.4-6, 2002-GR-14.8.46.3-6,
      *>    2014-GR-14.9.46.3-6, GR-14.9.50.4-7, 2002-GR-14.8.46.3-7,
      *>    2014-GR-14.9.46.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8127. ISO 13.18.17.4 GR1 (2002 13.16.16.3 GR1,
      *> 2014 13.18.17.3 GR1): where format validation establishes a
      *> default value, "any subsequent reference to that data item
      *> during the execution of the current VALIDATE statement uses
      *> the default value rather than the actual content of the
      *> item". So is the argument of a function in one, in the
      *> DEFAULT identifier and in a VARYING expression. In the first
      *> statement A is 1 and T(2) reads 4; in the others A reads 2
      *> and T(3) reads 4. NXT adds 1. B is all spaces, so it reads
      *> M(5), "e", and goes to O(4) and O(NXT(A)). The counter K
      *> begins at NXT(A) + 2 and steps by A. C is valid on format
      *> and invalid on relation, so ST takes M(4). The third
      *> statement is a contained program's, on the same global
      *> record.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9.
       01  R PIC 9.
       PROCEDURE DIVISION USING P RETURNING R.
       M1.
           COMPUTE R = P + 1
           GOBACK.
       END FUNCTION NXT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OT GLOBAL.
           05  O  PIC X OCCURS 9.
       01  MT GLOBAL VALUE "abcdefghi".
           05  M  PIC X OCCURS 9.
       01  REC GLOBAL.
           05  A  PIC 9 DEFAULT 2.
           05  T  PIC 9 OCCURS 3 DEFAULT 4.
           05  B  PIC X DEFAULT M(NXT(T(NXT(A))))
                    DESTINATION IS O(T(NXT(A))) O(NXT(A)).
           05  V  PIC X OCCURS 2 VARYING K FROM NXT(A) + 2 BY A
                    DESTINATION IS O(K).
           05  C  PIC 9 INVALID WHEN T(NXT(A)) = 4.
       01  RX REDEFINES REC PIC X(8).
       01  SG GLOBAL.
           05  ST PIC X VALIDATE-STATUS IS M(T(NXT(A)))
                    WHEN ERROR FOR C.
       PROCEDURE DIVISION.
       M1.
           MOVE ALL "." TO OT
           MOVE "11XX uv7" TO RX
           VALIDATE REC
           DISPLAY "1 [" OT "] [" SG "]"
           MOVE ALL "." TO OT
           MOVE "X11X uv7" TO RX
           VALIDATE REC
           DISPLAY "2 [" OT "] [" SG "]"
           CALL "N5C"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5C.
       PROCEDURE DIVISION.
       M1.
           MOVE ALL "." TO OT
           VALIDATE REC
           DISPLAY "3 [" OT "] [" SG "]"
           EXIT PROGRAM.
       END PROGRAM N5C.
       END PROGRAM N5.
