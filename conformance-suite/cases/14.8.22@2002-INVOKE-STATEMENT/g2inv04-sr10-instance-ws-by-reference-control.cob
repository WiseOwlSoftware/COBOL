      *>--- conformance-case
      *> id: g2inv04-sr10-instance-ws-by-reference-control
      *> rules: [2002-SR-14.8.22.2-10, 2014-SR-14.9.22.2-10,
      *>    SR-14.9.23.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2inv04-sr10-instance-ws-by-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV12-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE G2INV04C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV04C "NEW" RETURNING T.
           INVOKE T "RUNIT".
           STOP RUN.
       END PROGRAM G2INV12-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LD PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "BUMP" USING BY REFERENCE LD.
           IF OD = 5
               DISPLAY "OD=5"
           END-IF.
       END METHOD RUNIT.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
       MAIN.
           ADD 1 TO LK-N.
       END METHOD BUMP.
       END OBJECT.
       END CLASS G2INV04C.
