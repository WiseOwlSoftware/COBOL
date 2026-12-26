*>--- conformance-case
*> id: pb1368_constant_from_compilation_variable
*> rules: [GR-7.3.11.4-1, SR-8.3.2.2-1, GR-13.10.4-1, GR-13.10.4-2, FMT-13.10.2, 2002-GR-7.2.9.3-1,
*>    2014-GR-7.1-p7, 2014-GR-7.2-p7, 2014-GR-7.3.4-p1,
*>    2014-GR-8.1.2-T2.3, 2014-GR-7.3.9.3-1, 2014-SR-8.3.1.1.1-1,
*>    2014-GR-13.10.3-1, 2014-GR-13.10.3-2, 2002-GR-7.1-2, 2002-GR-7.2.4-p1,
*>    2002-SR-8.3.1.1.1-1, 2002-GR-13.9.3-1, 2002-GR-13.9.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB1368 / PB1228 - CONSTANT ... FROM compilation-variable-name-1 (ISO 13.10, 2002).
      *> 7.3.11.4 GR1: "In text that follows a DEFINE directive specifying compilation-variable-name-1 without the
      *> OFF phrase, compilation-variable-name-1 may be used ... in a constant entry where the FROM phrase is
      *> specified." 13.10.4 GR1: the constant is "as if ... the text represented by compilation-variable-name-1
      *> were written where constant-name-1 is written"; GR2: its class and category are those of that literal.
      *>   CN = 3     a numeric literal (an integer, so it may set a PICTURE repetition, 13.10.3 SR2)
      *>   CA = ABC   an alphanumeric literal
      *>   CE = 14    an arithmetic expression, 2 + 3 * 4 (7.3.11.4 GR6 evaluates it when the DEFINE is processed)
      *>   CR = 2.5   a non-integer numeric literal: R2 = CR * 2 = 5.0
      *>   J  = 42    FROM CQ names the COMPILATION VARIABLE CQ, never the constant CQ (= 7) beside it:
      *>              8.3.2.2 1) "a compilation-variable-name may be the same as any other type of user-defined word"
      *>   CT = 1     the definition in force AT THE ENTRY: T is redefined to 2 (OVERRIDE) only after CT
      *>   CU = 2     ... and CU, written after the redefinition, reads 2
      *>   W  = ZZZ   PIC X(CN)
      *>   NS = PQ    CNA is N"PQ", of class national: it is the argument of DISPLAY-OF, which shall be of class national
      *>              (§2023:15.26.3 AR1), and is refused there if the variable is kept as an alphanumeric string
      *>   BT = 010   CBO is B"101", of class boolean: it is the operand of B-NOT, which takes no alphanumeric literal
      *> The negative halves: negative/constant-from-compilation-variable (never defined, 13.10.3 SR8),
      *> negative/pb1368-constant-from-after-define-off (7.3.11.4 GR2) and
      *> negative/pb1368-constant-from-defined-later (a DEFINE after the entry does not reach it).
       >>DEFINE N AS 3
       >>DEFINE A AS "ABC"
       >>DEFINE E AS 2 + 3 * 4
       >>DEFINE R AS 2.5
       >>DEFINE CQ AS 42
       >>DEFINE T AS 1
       >>DEFINE NAT AS N"PQ"
       >>DEFINE BOO AS B"101"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368CFROM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CN CONSTANT FROM N.
       01 CA CONSTANT FROM A.
       01 CE CONSTANT FROM E.
       01 CR CONSTANT FROM R.
       01 CQ CONSTANT AS 7.
       01 J  CONSTANT FROM CQ.
       01 CT CONSTANT FROM T.
       >>DEFINE T AS 2 OVERRIDE
       01 CU CONSTANT FROM T.
       01 CNA CONSTANT FROM NAT.
       01 CBO CONSTANT FROM BOO.
       01 W  PIC X(CN).
       01 NS PIC X(2).
       01 BT PIC 1(3).
       01 BT-E PIC X(3).
       01 R2 PIC 9V9.
       01  CN-E PIC X.
       01  R2-E PIC 9.9.
       01  CA-E PIC X(3).
       01  CE-E PIC X(2).
       01  J-E PIC X(2).
       01  CQ-E PIC X.
       01  CT-E PIC X.
       01  CU-E PIC X.
       01  W-E PIC X(3).
       PROCEDURE DIVISION.
           MOVE ALL "Z" TO W
           COMPUTE R2 = CR * 2
           MOVE CN TO CN-E
           MOVE CA TO CA-E
           MOVE CE TO CE-E
           MOVE J TO J-E
           MOVE CQ TO CQ-E
           DISPLAY "CN=" CN-E " CA=" CA-E " CE=" CE-E " J=" J-E " CQ=" CQ-E
           MOVE R2 TO R2-E
           MOVE CT TO CT-E
           MOVE CU TO CU-E
           IF W = N"ZZZ"
               MOVE "ZZZ" TO W-E
           ELSE
               MOVE ALL "?" TO W-E
           END-IF
           DISPLAY "CT=" CT-E " CU=" CU-E " W=" W-E " R2=" R2-E
           MOVE FUNCTION DISPLAY-OF(CNA) TO NS
           COMPUTE BT = B-NOT CBO
           MOVE BT TO BT-E
           DISPLAY "NS=" NS " BT=" BT-E
           STOP RUN.
