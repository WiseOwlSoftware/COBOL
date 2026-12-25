      *>--- conformance-case
      *> id: s14-call-restricted-pointer-signature-ok
      *> rules: [2014-SR-14.9.4.2-14, SR-14.9.4.3-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of s14-call-restricted-pointer-signature:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPA-C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM S14RPPA-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPC-C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       END PROGRAM S14RPPC-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14RPPA-C
           PROGRAM S14RPPC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO S14RPPA-C.
       01 PP TYPE PPT.
       01 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM S14RPPA-C
           CALL PP AS S14RPPA-C USING BY CONTENT N
           STOP RUN.
       END PROGRAM S14RPPM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPA-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "A"
           GOBACK.
       END PROGRAM S14RPPA-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPPC-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "C"
           GOBACK.
       END PROGRAM S14RPPC-C.
