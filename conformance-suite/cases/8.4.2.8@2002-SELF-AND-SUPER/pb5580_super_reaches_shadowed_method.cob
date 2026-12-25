      *>--- conformance-case
      *> id: pb5580_super_reaches_shadowed_method
      *> rules: [2002-GR-8.4.2.8.3-3, 2002-GR-8.4.2.8.3-4,
      *>    2014-GR-8.4.2.8.3-3, 2014-GR-8.4.2.8.3-4,
      *>    2014-FMT-8.4.2.8.1, 2002-FMT-8.4.2.8.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB5580 - a SUPER whose method a class of several
      *> superclasses shadows. Each expected line is derived from the
      *> 2002 text (8.4.2.8.3; 2023 8.4.3.8.4 says the same):
      *> P58TC INHERITS FROM P58TA P58TB; both define M1 and the factory
      *> method FM, so P58TC's lineage binds P58TA's first (9.3.5 item
      *> L2.2, left to right as written).
      *> A-M1 / V=1 - P58TA OF SUPER "M1": GR4, only P58TA's methods.
      *> B-M1 7 / C-WHO / V=7 - P58TB OF SUPER "M1": GR4, only P58TB's
      *>   methods, so P58TB's M1 runs although P58TA's shadows it, on
      *>   P58TB's own data (BN VALUE 7), and its SELF "WHO" resolves on
      *>   the runtime class (GR2), P58TC's override.
      *> A-M1 / V=1 - SELF "M1" binds P58TA's (9.3.5 item L2.2).
      *> A-FM / B-FM - the same two searches of the factory methods.
      *> P58DD INHERITS FROM P58DB P58DC; both inherit P58DA, and all
      *> three define M; P58DB's M ends INVOKE SUPER "M".
      *> B-M / A-M - P58DB OF SUPER "M": P58DB's M. Its SUPER searches
      *>   the methods of the runtime class P58DD, ignoring P58DB and
      *>   its subclass P58DD (GR3; 2023 8.4.3.8.4 GR3 says so in
      *>   words). P58DD's lineage, depth-first left to right (9.3.5
      *>   item L2.2), is P58DD P58DB P58DA P58DC, so P58DA's M, not
      *>   P58DC's (a breadth-first reading would give C-M).
      *> C-M / B-M / A-M - P58DC OF SUPER "M": P58DC's M, though
      *>   P58DB's shadows it. Its SUPER "M" searches the methods of
      *>   the runtime class P58DD, ignoring P58DC and its subclass
      *>   P58DD (GR3), so over P58DD P58DB P58DA it selects P58DB's
      *>   M, whose SUPER selects P58DA's as above.
      *> B-M / A-M - INVOKE O "M" binds P58DB's (9.3.5 item L2.2).
      *> C-M / A-M - in an object of P58DC the same SUPER "M" searches
      *>   P58DC's lineage past P58DC: P58DA's M.
      *> Fails if a qualified SUPER runs the first superclass's method,
      *> if a SUPER in an inherited method skips the runtime class's
      *> lineage order, or if a SUPER binds once for every runtime
      *> class (P58DA's M in a P58DD object after C-M).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58TC
           CLASS P58DD
           CLASS P58DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE P58TC.
       01 D USAGE OBJECT REFERENCE P58DD.
       01 C USAGE OBJECT REFERENCE P58DC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58TC "NEW" RETURNING T.
           INVOKE T "RUNIT".
           INVOKE P58TC "RUNF".
           INVOKE P58DD "NEW" RETURNING D.
           DISPLAY "-- B OF SUPER".
           INVOKE D "RUNB".
           DISPLAY "-- C OF SUPER".
           INVOKE D "RUNC".
           DISPLAY "-- M".
           INVOKE D "M".
           DISPLAY "-- C".
           INVOKE P58DC "NEW" RETURNING C.
           INVOKE C "M".
           STOP RUN.
       END PROGRAM PB5580S.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58TA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
           DISPLAY "A-FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-M1".
           MOVE 1 TO R.
       END METHOD M1.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "A-WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58TA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58TB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
           DISPLAY "B-FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BN PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  BN-E PIC X.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE BN TO BN-E
           DISPLAY "B-M1 " BN-E.
           INVOKE SELF "WHO".
           MOVE BN TO R.
       END METHOD M1.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "B-WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58TB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58TC INHERITS FROM P58TA P58TB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58TA
           CLASS P58TB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNF.
       PROCEDURE DIVISION.
           INVOKE P58TA OF SUPER "FM".
           INVOKE P58TB OF SUPER "FM".
       END METHOD RUNF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-WHO".
       END METHOD WHO.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 V PIC 9.
       01  V-E PIC X.
       PROCEDURE DIVISION.
           INVOKE P58TA OF SUPER "M1" RETURNING V.
           MOVE V TO V-E
           DISPLAY "V=" V-E.
           INVOKE P58TB OF SUPER "M1" RETURNING V.
           MOVE V TO V-E
           DISPLAY "V=" V-E.
           INVOKE SELF "M1" RETURNING V.
           MOVE V TO V-E
           DISPLAY "V=" V-E.
       END METHOD RUNIT.
       END OBJECT.
       END CLASS P58TC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58DA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS P58DA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58DB INHERITS FROM P58DA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58DA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58DB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58DC INHERITS FROM P58DA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58DA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58DC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58DD INHERITS FROM P58DB P58DC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58DB
           CLASS P58DC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNB.
       PROCEDURE DIVISION.
           INVOKE P58DB OF SUPER "M".
       END METHOD RUNB.
       METHOD-ID. RUNC.
       PROCEDURE DIVISION.
           INVOKE P58DC OF SUPER "M".
       END METHOD RUNC.
       END OBJECT.
       END CLASS P58DD.
