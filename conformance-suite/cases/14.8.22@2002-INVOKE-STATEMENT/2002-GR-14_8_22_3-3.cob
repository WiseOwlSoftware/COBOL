      *>--- conformance-case
      *> id: 2002-GR-14_8_22_3-3
      *> rules: [2002-GR-14.8.22.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.3 GR3: the sequence of arguments and of formal
      *> parameters determines the correspondence. "This
      *> correspondence is positional and not by name equivalence."
      *> The arguments are L2 and L1, "B" and "A"; the method's
      *> formal parameters are L1 and L2, in this order. By position
      *> its L1 is "B" and its L2 "A"; by name it would display AB.
      *> What the method moves to its L2 comes back in the second
      *> argument, L1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVPOSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE INVPOSC.
       01 L1 PIC X VALUE "A".
       01 L2 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE INVPOSC "NEW" RETURNING O
           INVOKE O "SHOW" USING L2 L1
           DISPLAY "L1=" L1 " L2=" L2
           STOP RUN.
       END PROGRAM INVPOS.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVPOSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X.
       01 L2 PIC X.
       PROCEDURE DIVISION USING L1 L2.
       MAIN-P.
           DISPLAY "METHOD " L1 L2
           MOVE "2" TO L2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS INVPOSC.
