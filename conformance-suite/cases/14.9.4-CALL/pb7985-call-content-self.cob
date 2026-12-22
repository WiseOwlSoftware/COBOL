      *>--- conformance-case
      *> id: pb7985-call-content-self
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7985. SELF is a predefined object reference, which
      *> no entry of a section defines. "Identifier-2 shall reference
      *> an address-identifier or a data item defined in the file,
      *> working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3
      *> has the communication section too). The sentence has no BY
      *> phrase as its condition, and identifier-2 is the BY CONTENT
      *> operand of the CALL that names no prototype. Expected:
      *> COBOL1677 for SELF BY CONTENT. BY REFERENCE it is refused as a
      *> receiving operand (pb1551-call-by-reference-self).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7985FK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB7985FK.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP PIC X(4) VALUE "PROP" PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "GET4" TO R.
           GOBACK.
       END METHOD GET4.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
           CALL "PB7985FS" USING BY CONTENT SELF.
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS PB7985FK.
