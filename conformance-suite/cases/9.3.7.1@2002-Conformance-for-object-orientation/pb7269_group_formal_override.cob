      *>--- conformance-case
      *> id: pb7269_group_formal_override
      *> rules: [2002-GR-9.3.7.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 p2: "An alphanumeric group item that is not
      *>   strongly typed is, for the purpose of conformance checking,
      *>   considered to be equivalent to an elementary alphanumeric
      *>   data item of the same length."
      *> §2002:11.6.2 SR9: a method of an inherited name has "the
      *>   parameter declarations, returning item, and exceptions that
      *>   may be raised on the procedure division header shall obey the
      *>   rules of conformance according to 9.3.7.1.2".
      *> PB69OS's SHOW OVERRIDE (§2002:11.6.2 SR3 pairs it with
      *>   PB69OB's SHOW by name) describes P as a 2+4 group and R as a
      *>   2+2 group where PB69OB's SHOW has PIC X(6) and PIC X(4); each
      *>   group is equivalent to the elementary item of its length, so
      *>   the override conforms. The INVOKE through a PB69OB reference
      *>   runs the override: it shows the argument's two parts and
      *>   returns "SBOK". Fails if the override is refused (the group
      *>   compared clause by clause) or the base method runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB69OB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       01 R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
           MOVE "BASE" TO R
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB69OB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB69OS INHERITS PB69OB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB69OB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(2).
          05 P2 PIC X(4).
       01 R.
          05 R1 PIC X(2).
          05 R2 PIC X(2).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
           DISPLAY P1 "/" P2
           MOVE "SB" TO R1
           MOVE "OK" TO R2
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB69OS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB69OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB69OB
           CLASS PB69OS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE PB69OB.
       01 W PIC X(6) VALUE "ABCDEF".
       01 RR PIC X(4).
       PROCEDURE DIVISION.
           INVOKE PB69OS "NEW" RETURNING OREF
           INVOKE OREF "SHOW" USING BY REFERENCE W RETURNING RR
           DISPLAY RR
           STOP RUN.
       END PROGRAM PB69OM.
