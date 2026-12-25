      *>--- conformance-case
      *> id: oo-inherits-diamond
      *> rules: [GR-11.3.4-4, GR-11.3.4-2, SR-11.3.3-6, SR-8.4.3.8.3-4,
      *>    GR-8.4.3.8.4-4, FMT-11.3.2, GR-9.3.9-p1, 2014-DOC-A.4.9-1,
      *>    2014-GR-11.3.3-2, 2014-GR-11.3.3-4, 2014-SR-11.3.2-6,
      *>    2014-GR-9.3.9-p1, FMT-8.4.3.8.2, GR-13.5.4-1,
      *>    2014-GR-13.5.3-1, 2002-GR-13.4.3-1, GR-13.7.4-4,
      *>    2002-GR-9.3.9-p1, FMT-10.6.1, 2002-SR-11.2.2-6,
      *>    2002-GR-11.2.3-2, 2002-GR-11.2.3-4, 2002-GR-13.6.3-4,
      *>    2014-GR-13.7.3-4, 2002-GR-9.3.5-L2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> ISO §2023:11.3.4 GR4's OWN subject, the DIAMOND (kb/Work PB5580): "If the same class is inherited more than
      *> once, then only one copy of the data for that class is added to object-class-name-1." DIAMD INHERITS FROM
      *> DIAMB DIAMC, and both inherit DIAMA, so DIAMD inherits DIAMA twice, indirectly (the rule's NOTE).
      *> Expected, each line from the standard:
      *>   "B SEES X1"   - SETV stores into DIAMA's V; DIAMB's SHOWB reads it through SELF "GETV". GR2 with §2023:9.3.9:
      *>                   the subclass has all the methods and data of the inherited classes.
      *>   "C SEES X1"   - DIAMC's SHOWC reads V through SELF too: ONE copy of DIAMA's data (GR4), so the value DIAMB's
      *>                   path set is the value DIAMC's path reads. Two copies would print spaces here.
      *>   "A-M1-FINAL"  - DIAMA's M1 is FINAL and reaches DIAMD through DIAMB and through DIAMC; §2023:11.3.3 SR6,
      *>                   second sentence: "it may be specified with the FINAL clause".
      *>   "C WHO DIAMC" - "DIAMC OF SUPER" (SR4: DIAMC is in the INHERITS clause) searches only DIAMC's methods
      *>                   (§2023:8.4.3.8.4 GR4); WHO is defined by the second superclass alone, so a search that
      *>                   did not reach DIAMC's definitions finds no method (EC-OO-METHOD) instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIAMMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE DIAMD.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DIAMD "NEW" RETURNING D.
           INVOKE D "SETV" USING "X1".
           INVOKE D "SHOWB".
           INVOKE D "SHOWC".
           INVOKE D "M1".
           INVOKE D "ASKC".
           STOP RUN.
       END PROGRAM DIAMMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(2).
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(2).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETV.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETV.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1-FINAL".
       END METHOD M1.
       END OBJECT.
       END CLASS DIAMA.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMB INHERITS FROM DIAMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "B SEES " T.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS DIAMB.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMC INHERITS FROM DIAMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "C SEES " T.
       END METHOD SHOWC.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "C WHO DIAMC".
       END METHOD WHO.
       END OBJECT.
       END CLASS DIAMC.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMD INHERITS FROM DIAMB DIAMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMB
           CLASS DIAMC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ASKC.
       PROCEDURE DIVISION.
           INVOKE DIAMC OF SUPER "WHO".
       END METHOD ASKC.
       END OBJECT.
       END CLASS DIAMD.
