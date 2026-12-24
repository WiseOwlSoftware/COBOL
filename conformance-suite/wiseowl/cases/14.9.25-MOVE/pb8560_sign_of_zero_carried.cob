      *>--- conformance-case
      *> id: pb8560_sign_of_zero_carried
      *> rules: [2002-GR-14.8.24.3-4, 2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8560 - THE SIGN OF A ZERO IN A FLOATING-POINT ITEM,
      *> AND WHAT CARRIES A PACKED ONE (docs/conformance/3/
      *> D-EDIT-SIGN-ZERO.md). A floating-point item is an ISO/IEC 60559
      *> binary32 or binary64 number here, whose zero has a sign, so it
      *> holds the sign of the sending operand (§2002:14.8.24.3 GR4b.1,
      *> §2023:14.9.25.4 GR6d.2.a), and hands it on.
      *>  SHORT, LONG, PACK-F, F TO F   a negative zero moved to a
      *>           floating-point item and back: -00.
      *>  TRUNC F  -0.4 in FLOAT-LONG, truncated to S99: -00.
      *>  LIT F, VAL F   -0 moved, and a VALUE -0: -00. ZERO F: +00.
      *>  MULT F   COMPUTE F = -5 * 0 stores the zero ISO/IEC 60559
      *>           arithmetic gives, which is negative: -00.
      *>  MAX PACK, MAX F   the content of an argument (§2023:15.59.4
      *>           RV1): -00.
      *>  MEDIAN   of three, "the content of the argument whose value is
      *>           the middle value" (§2023:15.61.1): -00; of two, their
      *>           arithmetic mean: +00.
      *>  BY REF   a function's packed formal parameter is the caller's
      *>           item, and its returned item is packed: -00.
      *>  BY VALUE the argument is stored as by a COMPUTE (§2023:14.2.3
      *>           GR9), whose zero is positive here: +00.
      *>  PROP     a packed and a floating-point object property: -00.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8560R.
       DATA DIVISION.
       LINKAGE SECTION.
       01  F           PIC S99 PACKED-DECIMAL.
       01  R           PIC S99 PACKED-DECIMAL.
       PROCEDURE DIVISION USING F RETURNING R.
           MOVE F TO R.
           GOBACK.
       END FUNCTION PB8560R.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8560V.
       DATA DIVISION.
       LINKAGE SECTION.
       01  F           PIC S99 PACKED-DECIMAL.
       01  R           PIC S99 PACKED-DECIMAL.
       PROCEDURE DIVISION USING BY VALUE F RETURNING R.
           MOVE F TO R.
           GOBACK.
       END FUNCTION PB8560V.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8560P INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q           PIC S99 PACKED-DECIMAL PROPERTY.
       01  D           USAGE FLOAT-LONG PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB8560P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8560P
           PROPERTY Q
           PROPERTY D
           FUNCTION PB8560R
           FUNCTION PB8560V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O           USAGE OBJECT REFERENCE PB8560P.
       01  S3          PIC S999 VALUE -100.
       01  P           PIC S99 PACKED-DECIMAL.
       01  FS          USAGE FLOAT-SHORT.
       01  FL          USAGE FLOAT-LONG.
       01  FV          USAGE FLOAT-LONG VALUE -0.
       01  F5          USAGE FLOAT-LONG VALUE -5.
       01  G.
           05  L       PIC S99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE S3 TO L.
           MOVE S3 TO P.
           MOVE L TO FS.
           MOVE L TO FL.
           MOVE 1 TO L.
           MOVE FS TO L.
           DISPLAY "SHORT    [" G "]".
           MOVE 1 TO L.
           MOVE FL TO L.
           DISPLAY "LONG     [" G "]".
           MOVE P TO FL.
           MOVE 1 TO L.
           MOVE FL TO L.
           DISPLAY "PACK-F   [" G "]".
           MOVE FL TO FS.
           MOVE 1 TO FL.
           MOVE FS TO FL.
           MOVE 1 TO L.
           MOVE FL TO L.
           DISPLAY "F TO F   [" G "]".
           MOVE -0.4 TO FL.
           MOVE FL TO L.
           DISPLAY "TRUNC F  [" G "]".
           MOVE -0 TO FL.
           MOVE 1 TO L.
           MOVE FL TO L.
           DISPLAY "LIT F    [" G "]".
           MOVE 1 TO L.
           MOVE FV TO L.
           DISPLAY "VAL F    [" G "]".
           MOVE 0 TO FL.
           MOVE FL TO L.
           DISPLAY "ZERO F   [" G "]".
           COMPUTE FL = F5 * 0.
           MOVE FL TO L.
           DISPLAY "MULT F   [" G "]".
           MOVE FUNCTION MAX(P P) TO L.
           DISPLAY "MAX PACK [" G "]".
           MOVE FUNCTION MAX(F5 FV) TO L.
           DISPLAY "MAX F    [" G "]".
           MOVE FUNCTION MEDIAN(5 P -5) TO L.
           DISPLAY "MEDIAN 3 [" G "]".
           MOVE FUNCTION MEDIAN(P P) TO L.
           DISPLAY "MEDIAN 2 [" G "]".
           MOVE PB8560R(P) TO L.
           DISPLAY "BY REF   [" G "]".
           MOVE PB8560V(P) TO L.
           DISPLAY "BY VALUE [" G "]".
           INVOKE PB8560P "NEW" RETURNING O.
           MOVE S3 TO Q OF O.
           MOVE Q OF O TO L.
           DISPLAY "PROP     [" G "]".
           MOVE P TO D OF O.
           MOVE 1 TO L.
           MOVE D OF O TO L.
           DISPLAY "PROP F   [" G "]".
           STOP RUN.
       END PROGRAM PB8560CA.
