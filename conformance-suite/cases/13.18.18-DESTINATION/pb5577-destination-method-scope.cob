      *>--- conformance-case
      *> id: pb5577-destination-method-scope
      *> rules: [SR-13.18.18.3-1, GR-13.18.18.4-2, 2014-SR-14.9.46.2-1,
      *>    2002-SR-14.8.46.2-1, SR-14.9.50.3-1, 2002-SR-13.16.17.2-1,
      *>    2014-SR-13.18.18.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> A DESTINATION clause's identifier-1 is a reference its entry's
      *> source element makes (kb/Work PB5577 review R1-1). In a method's
      *> LOCAL-STORAGE, A's DESTINATION B names the method's own B
      *> (ISO §2023:11.7.4 GR5); the object's OA, validated inside the
      *> method, distributes to the object's OB, not to the method's own
      *> OB of that spelling. VALIDATE moves each content to its
      *> identifier-1 (§2023:13.18.18.4 GR2).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB5577MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1.
          05 OA PIC 9 DESTINATION OB.
       01 OB PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9.
       01 OB PIC 9 VALUE 5.
       01  B-E PIC X.
       01  OB-E PIC X.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           MOVE 8 TO OA
           VALIDATE OR1
           MOVE B TO B-E
           MOVE OB TO OB-E
           DISPLAY B-E " " OB-E
           GOBACK.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  OB-E PIC X.
       PROCEDURE DIVISION.
           MOVE OB TO OB-E
           DISPLAY "OBJECT OB " OB-E
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS PB5577MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577MD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5577MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB5577MC.
       PROCEDURE DIVISION.
           INVOKE PB5577MC "NEW" RETURNING O
           INVOKE O "M1"
           INVOKE O "M2"
           STOP RUN.
       END PROGRAM PB5577MD.
