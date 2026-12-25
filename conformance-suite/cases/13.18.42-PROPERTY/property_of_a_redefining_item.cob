      *>--- conformance-case
      *> id: property_of_a_redefining_item
      *> rules: [2002-GR-13.16.40.3-1, 2002-GR-13.16.40.3-2,
      *>     2014-GR-13.18.42.3-1, 2014-GR-13.18.42.3-2,
      *>     GR-13.18.42.4-1, GR-13.18.42.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.4 GR2: the parameter of the implicit SET
      *> method has the data description of the subject of the entry,
      *> except (among others) "a REDEFINES clause in the description
      *> of the subject of the entry". RVW redefines B. The value goes
      *> from the parameter to RVW by MOVE, so B, the same storage,
      *> holds 1234, and B2, the item after it, keeps its value.
      *> GR1 leaves the same clause out of the item that the implicit GET
      *> method returns: KEEP, a second object, still has the VALUE of B,
      *> 5678, when its RVW is read.
      *> Fails if the entry is refused, or if the value does not reach
      *> the storage that RVW shares with B.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRREDFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC X(4) VALUE "5678".
       01  RVW REDEFINES B PIC 9(4) PROPERTY.
       01  B2 PIC X(4) VALUE "YYYY".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B=" B " B2=" B2.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS PRREDFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRREDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRREDFK
           PROPERTY RVW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE PRREDFK.
       01  KEEP USAGE OBJECT REFERENCE PRREDFK.
       01  E1 PIC Z(3)9.
       01  E2 PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PRREDFK "NEW" RETURNING O
           INVOKE PRREDFK "NEW" RETURNING KEEP
           INVOKE O "SHOWB"
           MOVE 1234 TO RVW OF O
           INVOKE O "SHOWB"
           MOVE RVW OF O TO E1
           MOVE RVW OF KEEP TO E2
           DISPLAY "GET " E1 " " E2
           STOP RUN.
       END PROGRAM PRREDF.
