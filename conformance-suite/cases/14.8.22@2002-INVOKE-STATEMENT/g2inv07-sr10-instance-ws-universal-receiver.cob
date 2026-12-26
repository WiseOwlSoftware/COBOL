      *>--- conformance-case
      *> id: g2inv07-sr10-instance-ws-universal-receiver
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    2002-SR-14.8.22.2-6, 2014-SR-14.9.22.2-6, SR-14.9.23.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2inv07-sr10-instance-ws-universal-receiver-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR6 (§2014:14.9.22.2 SR6, §2002:14.8.22.2 SR6):
      *> "If identifier-1 references a universal object reference,
      *> neither the BY CONTENT nor the BY VALUE phrase shall be
      *> specified and the BY REFERENCE phrase, if not specified
      *> explicitly, is assumed implicitly." LU is universal and OD has
      *> no BY phrase, so OD is identifier-3, and by SR10 "Identifier-3
      *> shall not reference a data item defined in the file or
      *> working-storage section of a factory or instance object." OD
      *> is in the working-storage section of the instance object.
      *> Fails if such an argument is passed by content instead, as it
      *> is through a reference that is not universal (SR14).
       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV07K INHERITS FROM BASE.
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
<<         INVOKE LU "BUMP" USING OD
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
       END CLASS G2INV07K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV07K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T USAGE OBJECT REFERENCE G2INV07K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2INV07K "New" RETURNING T
           INVOKE T "RUNIT"
           STOP RUN.
       END PROGRAM G2INV07.
