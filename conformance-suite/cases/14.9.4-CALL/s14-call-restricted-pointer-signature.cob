      *>--- conformance-case
      *> id: s14-call-restricted-pointer-signature
      *> rules: [2014-SR-14.9.4.2-14, SR-14.9.4.3-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: s14-call-restricted-pointer-signature-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR14: PP is restricted to S14RPPA, so the
      *> prototype of the marked CALL has that signature. S14RPPC takes six
      *> digits where S14RPPA takes four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM S14RPPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPC IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       END PROGRAM S14RPPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14RPPA
           PROGRAM S14RPPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO S14RPPA.
       01 PP TYPE PPT.
       01 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM S14RPPA
<<         CALL PP AS S14RPPC USING BY CONTENT N
           STOP RUN.
       END PROGRAM S14RPPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "A"
           GOBACK.
       END PROGRAM S14RPPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "C"
           GOBACK.
       END PROGRAM S14RPPC.
