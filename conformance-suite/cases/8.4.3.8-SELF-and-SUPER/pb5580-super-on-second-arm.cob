      *>--- conformance-case
      *> id: pb5580-super-on-second-arm
      *> rules: [GR-8.4.3.8.4-3, SR-8.4.3.8.3-4, 2014-GR-9.3.6-L2.2,
      *>    GR-9.3.6-L2.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> 8.4.3.8.4 GR3: "If SUPER is specified for a method invocation,
      *> the method resolution is based on the set of methods defined
      *> within the runtime class of the object that invoked the object
      *> referenced by SELF and ignores all the methods defined in the
      *> class containing the invocation and all the methods defined in
      *> any subclass of that class." (kb/Work PB5580, review R1-1.)
      *> P58ED INHERITS FROM P58EB P58EC; both inherit P58EA, and all
      *> three define the method M and the factory method FM; the M and
      *> FM of P58EB and P58EC each end with an unqualified SUPER.
      *> P58ED's lineage, depth-first left to right as the INHERITS
      *> clause writes it (2002 9.3.5 item L2.2), is P58ED P58EB P58EA
      *> P58EC.
      *> C-M / B-M / A-M - P58EC OF SUPER "M" runs P58EC's M (GR4).
      *>   Its SUPER "M", in an object of P58ED, ignores P58EC and its
      *>   subclass P58ED, so it selects P58EB's M; that one's SUPER
      *>   ignores P58EB and P58ED and selects P58EA's.
      *> B-M / A-M - INVOKE D "M" binds P58EB's M first.
      *> C-M / A-M - in an object of P58EC the same SUPER "M" selects
      *>   P58EA's M, the only class of P58EC's lineage past P58EC.
      *> C-FM / B-FM / A-FM and C-FM / A-FM - the same searches of the
      *>   factory methods, on the factory objects of P58ED and P58EC.
      *> Fails if SUPER binds once for every runtime class (A-M right
      *> after the first C-M), or skips the runtime class's lineage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58ED
           CLASS P58EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE P58ED.
       01 C USAGE OBJECT REFERENCE P58EC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58ED "NEW" RETURNING D.
           DISPLAY "-- C OF SUPER".
           INVOKE D "RUNC".
           DISPLAY "-- M".
           INVOKE D "M".
           DISPLAY "-- C".
           INVOKE P58EC "NEW" RETURNING C.
           INVOKE C "M".
           DISPLAY "-- FACTORY".
           INVOKE P58ED "RUNF".
           INVOKE P58EC "FM".
           STOP RUN.
       END PROGRAM PB5580E.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EA INHERITS FROM BASE.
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
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EB INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-FM".
           INVOKE SUPER "FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58EC INHERITS FROM P58EA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-FM".
           INVOKE SUPER "FM".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
           INVOKE SUPER "M".
       END METHOD M.
       END OBJECT.
       END CLASS P58EC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58ED INHERITS FROM P58EB P58EC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58EB
           CLASS P58EC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNF.
       PROCEDURE DIVISION.
           INVOKE P58EC OF SUPER "FM".
       END METHOD RUNF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNC.
       PROCEDURE DIVISION.
           INVOKE P58EC OF SUPER "M".
       END METHOD RUNC.
       END OBJECT.
       END CLASS P58ED.
