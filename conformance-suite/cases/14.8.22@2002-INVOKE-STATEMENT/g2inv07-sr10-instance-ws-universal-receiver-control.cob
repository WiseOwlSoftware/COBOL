      *>--- conformance-case
      *> id: g2inv07-sr10-instance-ws-universal-receiver-control
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    2002-SR-14.8.22.2-6, 2014-SR-14.9.22.2-6, SR-14.9.23.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2inv07-sr10-instance-ws-universal-receiver: the
      *> argument LD is in the local-storage section of the method and
      *> may be passed by reference. BUMP receives it as OLD and
      *> changes it, and OD is left alone.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV07CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OD PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LU USAGE OBJECT REFERENCE.
       01  LD PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       RUNIT-P.
           SET LU TO SELF
           INVOKE LU "BUMP" USING LD
           DISPLAY "OD " OD
           DISPLAY "LD " LD
           GOBACK.
       END METHOD RUNIT.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK PIC X(3).
       PROCEDURE DIVISION USING LK.
       BUMP-P.
           DISPLAY "LK " LK
           MOVE "NEW" TO LK
           GOBACK.
       END METHOD BUMP.
       END OBJECT.
       END CLASS G2INV07CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV07C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV07CK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T USAGE OBJECT REFERENCE G2INV07CK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2INV07CK "New" RETURNING T
           INVOKE T "RUNIT"
           STOP RUN.
       END PROGRAM G2INV07C.
