      *>--- conformance-case
      *> id: pb5580_base_through_an_ancestor
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.2.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - a class of two superclasses that reaches the
      *> standard class BASE through the second, whose own lineage
      *> orders a class the two share otherwise. P58VC INHERITS FROM
      *> P58VA P58VB; P58VA and P58VB each inherit P58VZ, and P58VB
      *> also BASE. P58VC's lineage is P58VC P58VA P58VZ P58VB BASE
      *> (2002 9.3.5 item L2.2, depth first and left to right); 11.2.3
      *> GR2 inherits each class of it according to 9.3.9, so P58VC
      *> "has all the methods" and "all the data definitions" of
      *> P58VA, P58VZ and P58VB, and New (16.2.1) through BASE.
      *> Expected lines:
      *> A AAAA, B BBBB, Z ZZZZ - one P58VC object holds the data of
      *>   all three (9.3.9), each followed by WHO P58VA: SELF "WHO"
      *>   binds on the runtime class (8.4.2.8.3 GR2), whose lineage
      *>   inspects P58VA first, even from P58VB's and P58VZ's own
      *>   methods.
      *> Z YYYY / B ==== - O2 has its own copy of the data (9.3.9:
      *>   "Each instance object has its own copy of inherited data").
      *> Z ZZZZ / B BBBB again - O through references of class P58VZ
      *>   and P58VB (9.3.5: the class of the object binds).
      *> B ==== / Z ---- with WHO P58VB - a P58VB object of its own,
      *>   whose lineage P58VB P58VZ BASE puts its own WHO first.
      *> Fails if such a class is refused (it was COBOL8989 until the
      *> class it derives from could be an ancestor), or if the data
      *> or the method order follows the derivation instead of the
      *> INHERITS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ
           CLASS P58VB
           CLASS P58VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE P58VC.
       01 O2 USAGE OBJECT REFERENCE P58VC.
       01 Z  USAGE OBJECT REFERENCE P58VZ.
       01 B  USAGE OBJECT REFERENCE P58VB.
       PROCEDURE DIVISION.
           INVOKE P58VC "NEW" RETURNING O.
           INVOKE P58VC "NEW" RETURNING O2.
           INVOKE O "SETA" USING "AAAA".
           INVOKE O "SETB" USING "BBBB".
           INVOKE O "SETZ" USING "ZZZZ".
           INVOKE O2 "SETZ" USING "YYYY".
           INVOKE O "SHOWA".
           INVOKE O "SHOWB".
           INVOKE O "SHOWZ".
           INVOKE O2 "SHOWZ".
           INVOKE O2 "SHOWB".
           SET Z TO O.
           INVOKE Z "SHOWZ".
           SET B TO O.
           INVOKE B "SHOWB".
           INVOKE P58VB "NEW" RETURNING B.
           INVOKE B "SHOWB".
           INVOKE B "SHOWZ".
           STOP RUN.
       END PROGRAM PB5580V.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VZ.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO ZV.
       END METHOD SETZ.
       METHOD-ID. SHOWZ.
       PROCEDURE DIVISION.
           DISPLAY "Z " ZV.
           INVOKE SELF "WHO".
       END METHOD SHOWZ.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VZ".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VZ.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VA INHERITS FROM P58VZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO AV.
       END METHOD SETA.
       METHOD-ID. SHOWA.
       PROCEDURE DIVISION.
           DISPLAY "A " AV.
           INVOKE SELF "WHO".
       END METHOD SHOWA.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VA".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VB INHERITS FROM P58VZ BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC X(4) VALUE "====".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO BV.
       END METHOD SETB.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B " BV.
           INVOKE SELF "WHO".
       END METHOD SHOWB.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VB".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VC INHERITS FROM P58VA P58VB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VA
           CLASS P58VB.
       END CLASS P58VC.
