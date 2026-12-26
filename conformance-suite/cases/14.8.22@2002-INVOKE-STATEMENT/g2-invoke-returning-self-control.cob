      *>--- conformance-case
      *> id: g2-invoke-returning-self-control
      *> rules: [2002-SR-14.8.22.2-21, 2002-SR-8.4.2.8.2-2,
      *>    2014-SR-8.4.2.8.2-2, SR-8.4.3.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-invoke-returning-self: the RETURNING phrase
      *> names the object reference O, which holds NULL before and the
      *> object itself after the INVOKE statement.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV4CC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MKOBJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING RO.
       MK-P.
           SET RO TO SELF
           GOBACK.
       END METHOD MKOBJ.
       METHOD-ID. USEIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       USE-P.
           SET O TO NULL
           INVOKE SELF "MKOBJ" RETURNING O
           IF O = SELF
               DISPLAY "SELF RETURNED"
           ELSE
               DISPLAY "NOTHING RETURNED"
           END-IF
           GOBACK.
       END METHOD USEIT.
       END OBJECT.
       END CLASS G2INV4CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV4C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV4CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE G2INV4CC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2INV4CC "NEW" RETURNING X
           INVOKE X "USEIT"
           STOP RUN.
       END PROGRAM G2INV4C.
