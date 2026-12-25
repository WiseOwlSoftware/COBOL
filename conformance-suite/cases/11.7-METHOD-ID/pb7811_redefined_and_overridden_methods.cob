      *>--- conformance-case
      *> id: pb7811_redefined_and_overridden_methods
      *> rules: [2014-GR-9.3.5.1-p1, 2014-SR-9.3.9-p3,
      *>    2014-GR-9.3.9-p2, SR-11.7.3-3, SR-11.7.3-4,
      *>    2014-SR-11.7.2-4, GR-9.3.5.2-p1, SR-9.3.9-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - the two ways a subclass replaces an
      *> inherited method (§2014:11.7.2 SR3 and SR4 a),
      *> §2023:11.7.3 SR3 and SR4 a)). G2MIDY's WHO has the
      *> signature of G2MIDX's and specifies OVERRIDE. G2MIDA's
      *> GETR returns an object reference of G2MIDY where G2MIDB's
      *> returns one of G2MIDX: another USAGE clause, so another
      *> method resolution signature, declared without OVERRIDE; it
      *> conforms, being a subclass's reference. "it is the class
      *> of the actual object referenced at runtime that is used in
      *> resolving a method invocation" (§2023:9.3.6): GETR through
      *> a G2MIDB reference that holds a G2MIDA runs G2MIDA's GETR
      *> (its object says I AM Y), and one that holds a G2MIDB runs
      *> G2MIDB's (I AM X).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MID02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDB
           CLASS G2MIDA
           CLASS G2MIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE G2MIDB.
       01  RX USAGE OBJECT REFERENCE G2MIDX.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2MIDA "NEW" RETURNING OB.
           INVOKE OB "GETR" RETURNING RX.
           INVOKE RX "WHO".
           INVOKE G2MIDB "NEW" RETURNING OB.
           INVOKE OB "GETR" RETURNING RX.
           INVOKE RX "WHO".
           STOP RUN.
       END PROGRAM G2MID02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "I AM X".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2MIDX.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDY INHERITS FROM G2MIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "I AM Y".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2MIDY.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS G2MIDX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE G2MIDX.
       PROCEDURE DIVISION RETURNING R.
           INVOKE G2MIDX "NEW" RETURNING R.
       END METHOD GETR.
       END OBJECT.
       END CLASS G2MIDB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDA INHERITS FROM G2MIDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDB
           CLASS G2MIDY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE G2MIDY.
       PROCEDURE DIVISION RETURNING R.
           INVOKE G2MIDY "NEW" RETURNING R.
       END METHOD GETR.
       END OBJECT.
       END CLASS G2MIDA.
