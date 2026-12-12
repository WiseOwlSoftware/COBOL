      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2imi01-receive-into-inline-method-invocation
      *> rules: [2002-SR-8.4.2.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR1 - "Inline method invocation shall not be
      *> specified as a receiving operand." RECEIVE ... INTO identifier-1
      *> (§2002:A.2.5.1) is a communication-facility receiving operand:
      *> the message "is transferred to the receiving character positions
      *> of the area referenced by identifier-1" (§2002:A.2.5.3 GR3).
      *> Writing OB :: "GETX" there is the violation. Everything else is
      *> legal: CDIN is an input CD (§2002:A.2.5.2 SR1) and GETX returns
      *> PIC X(10), category alphanumeric (§2002:A.2.5.2 SR2), so the only
      *> ground for refusing the RECEIVE is SR1. The refusal is expected
      *> on the RECEIVE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IMI01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2IMI01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE G2IMI01C.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2IMI01C "NEW" RETURNING OB.
           RECEIVE CDIN MESSAGE INTO OB :: "GETX"
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE.
           STOP RUN.
       END PROGRAM G2IMI01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2IMI01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-X PIC X(10).
       PROCEDURE DIVISION RETURNING LK-X.
       MAIN-PARA.
           MOVE "ABC" TO LK-X.
       END METHOD GETX.
       END OBJECT.
       END CLASS G2IMI01C.
      *>--- test
      *> id: g2imi02_inline_invocation_valid_invoke_forms
      *> rules: [2002-SR-8.4.2.4.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR3 - "One of the INVOKE statements specified in
      *> general rule 1 shall be valid according to 14.8.22, INVOKE
      *> statement, syntax rules." Each inline invocation below has a
      *> valid equivalent INVOKE under the 2002 INVOKE syntax rules, so
      *> each must be accepted and return what that INVOKE returns
      *> (§2002:8.4.2.4.3 GR1):
      *>  - O :: "ECHO" (CA): CA is in the COMMUNICATION SECTION, which
      *>    §2002:14.8.22.2 SR9 admits for identifier-3 ("defined in the
      *>    file, working-storage, local-storage, linkage, or communication
      *>    section"); no BY phrase, so BY REFERENCE is implied (SR14).
      *>    ECHO returns its argument: "ECHO=QRST"
      *>  - O :: "DBL" (CN): the formal is BY VALUE and CN, a numeric
      *>    communication-section item, is of class numeric (SR15).
      *>    DBL returns 2 * 21: "DBL=0042"
      *>  - G2IMI02C :: "TAG" (CA): class-name-1 with a method of the
      *>    factory interface (SR3). TAG returns "F-" followed by its
      *>    argument: "TAG=F-QRST"
      *> A leg fails if the inline form is refused where its INVOKE is
      *> valid (the communication-section reach is 2002's alone) or if
      *> the value differs from the INVOKE's returned item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IMI02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2IMI02C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O  USAGE OBJECT REFERENCE G2IMI02C.
       01  W  PIC X(4).
       01  W6 PIC X(6).
       01  N  PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05  CA PIC X(4).
           05  CN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2IMI02C "NEW" RETURNING O.
           MOVE "QRST" TO CA.
           MOVE 21 TO CN.
           MOVE O :: "ECHO" (CA) TO W.
           DISPLAY "ECHO=" W.
           COMPUTE N = O :: "DBL" (CN).
           DISPLAY "DBL=" N.
           MOVE G2IMI02C :: "TAG" (CA) TO W6.
           DISPLAY "TAG=" W6.
           GOBACK.
       END PROGRAM G2IMI02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2IMI02C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LX PIC X(4).
       01  LR PIC X(6).
       PROCEDURE DIVISION USING LX RETURNING LR.
           STRING "F-" LX DELIMITED BY SIZE INTO LR.
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LX PIC X(4).
       01  LR PIC X(4).
       PROCEDURE DIVISION USING LX RETURNING LR.
           MOVE LX TO LR.
       END METHOD ECHO.
       METHOD-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LN PIC 9(4).
       01  LR PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LN RETURNING LR.
           COMPUTE LR = LN * 2.
       END METHOD DBL.
       END OBJECT.
       END CLASS G2IMI02C.
      *>--- test
      *> id: g2imi03-inline-by-value-alphanumeric-argument
      *> rules: [2002-SR-8.4.2.4.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR3 - "One of the INVOKE statements specified in
      *> general rule 1 shall be valid according to 14.8.22, INVOKE
      *> statement, syntax rules." O :: "DBL" (X) stands for INVOKE O
      *> "DBL" USING X RETURNING temp; DBL's formal is BY VALUE, and
      *> §2002:14.8.22.2 SR15 requires "identifier-5 shall be of class
      *> numeric, object or pointer" - X is alphanumeric, so no valid
      *> INVOKE exists and the inline invocation is refused. Everything
      *> else is legal (the same method takes the numeric N in g2imi02),
      *> so the only ground for refusal is SR3 through SR15. The refusal
      *> is expected on the COMPUTE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IMI03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2IMI03C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2IMI03C.
       01  X PIC X(4) VALUE "ABCD".
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2IMI03C "NEW" RETURNING O.
           COMPUTE N = O :: "DBL" (X).
           DISPLAY "N=" N.
           STOP RUN.
       END PROGRAM G2IMI03.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2IMI03C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LN PIC 9(4).
       01  LR PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LN RETURNING LR.
           COMPUTE LR = LN * 2.
       END METHOD DBL.
       END OBJECT.
       END CLASS G2IMI03C.
      *>--- test
      *> id: g2imi04-inline-invocation-returning-any-length
      *> rules: [2002-SR-8.4.2.4.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR4 - "The data item referenced in the RETURNING
      *> phrase of the invoked method's procedure division header shall
      *> not be described with the ANY LENGTH clause." GETV returns R,
      *> described PIC X ANY LENGTH. The method itself is legal:
      *> §2002:13.16.2.2 SR1 admits ANY LENGTH in an elementary level 1
      *> linkage entry of a method that is not a property method, and SR2
      *> lets that entry be the returning item; INVOKE OBJ "GETV"
      *> RETURNING W is accepted (it is the companion run noted in the
      *> adjudication). So the only ground for refusing OBJ :: "GETV" is
      *> SR4, and the refusal is expected on the MOVE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IMI04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2IMI04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE G2IMI04C.
       01  W   PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2IMI04C "NEW" RETURNING OBJ.
           MOVE OBJ :: "GETV" TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2IMI04.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2IMI04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE "AB" TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS G2IMI04C.
