*>--- conformance-case
*> id: pb1051_method_by_value_match
*> rules: [GR-9.3.6-L2.1, GR-9.3.6-L2.2, GR-9.3.6-L2.3, GR-9.3.6-L2.4, GR-9.3.6-L2.5, GR-9.3.6-L3.5,
*>    GR-13.7.4-4, SR-14.9.23.3-16, 2002-GR-13.6.3-4, 2002-SR-14.8.22.2-16,
*>    2014-GR-9.3.6-L3.5, 2014-GR-13.7.3-4]
*> accept: [2002, 2014]
*> requires: [2002-B.3-3, 2014-A.3-9]
*> source-format: free
*>---
      *> kb/Work PB1051 -- BY VALUE method formals. A by-value argument conforms to a numeric formal by the
      *> COMPUTE rules (§2002:14.7.1.2.2 SRL2.2a: "If the formal parameter is numeric, the conformance rules are the
      *> same as for a COMPUTE statement"), so a PIC 9(3) DISPLAY argument and a numeric literal conform to a
      *> PIC S9(4) BINARY formal. The method is INHERITED: it is declared in CBM and invoked on a DBM object
      *> (§2002:9.3.5 GRL2.2: "each inherited class upward in the hierarchy of inheritance is inspected").
      *> §2002:14.1.3 GR10: the by-value argument is the sender of "a COMPUTE statement without the ROUNDED phrase"
      *> into a record of the formal's description, so ADD2 receives 321 and 10 and returns 331, and TR receives
      *> 345 in its PIC 9(3) formal (the literal fits, so no EC-SIZE-TRUNCATION, §2002:14.6.4 GRL3.3).
      *> §2002:13.6.3 GR4: "access to formal parameters and the returning item is always guaranteed", so the
      *> RETURNING item of a method with BY VALUE formals is delivered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBM
           CLASS DBM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DBM.
       01 W3 PIC 9(3) VALUE 321.
       01 SUM-OUT PIC S9(6) BINARY.
       01 E PIC -(6)9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DBM "NEW" RETURNING O.
           INVOKE O "ADD2" USING BY VALUE W3 10 RETURNING SUM-OUT.
           MOVE SUM-OUT TO E.
           DISPLAY "SUM=" E.
           INVOKE O "TR" USING BY VALUE 345.
           STOP RUN.
       END PROGRAM PB1051M.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ADD2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) BINARY.
       01 B PIC S9(4) BINARY.
       01 R PIC S9(6) BINARY.
       PROCEDURE DIVISION USING BY VALUE A B RETURNING R.
           COMPUTE R = A + B.
       END METHOD ADD2.
       METHOD-ID. TR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9(3).
       01  E-E PIC ZZ9.
       LINKAGE SECTION.
       01 T PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE T.
           MOVE T TO E.
           MOVE E TO E-E
           DISPLAY "T=" E-E.
       END METHOD TR.
       END OBJECT.
       END CLASS CBM.

       IDENTIFICATION DIVISION.
       CLASS-ID. DBM INHERITS FROM CBM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBM.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS DBM.
