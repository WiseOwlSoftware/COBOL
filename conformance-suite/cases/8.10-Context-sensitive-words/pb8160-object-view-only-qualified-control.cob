      *>--- conformance-case
      *> id: pb8160-object-view-only-qualified-control
      *> rules: [SR-8.10-T3.2, 2002-SR-8.10-T1.38, 2014-SR-8.10-T1.50,
      *>    2014-GR-8.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb8160-object-view-only-qualified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB81602-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB81602C
           INTERFACE PB81602I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O-1 USAGE OBJECT REFERENCE PB81602C.
       01  O-X USAGE OBJECT REFERENCE.
       01  G-1.
           05  ONLY PIC X VALUE "A".
       01  Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB81602C "NEW" RETURNING O-1
           SET O-X TO O-1
           INVOKE O-1 "SHOW" USING O-X AS PB81602C
                       Z
                 DISPLAY ONLY
           STOP RUN.
       END PROGRAM PB81602-C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB81602I.
       PROCEDURE DIVISION.
       END INTERFACE PB81602I.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB81602C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB81602I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB81602I.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-1 USAGE OBJECT REFERENCE PB81602C.
       01  P-2 PIC X.
       PROCEDURE DIVISION USING P-1 P-2.
       SHOW-P.
           DISPLAY "[" P-2 "]".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB81602C.
