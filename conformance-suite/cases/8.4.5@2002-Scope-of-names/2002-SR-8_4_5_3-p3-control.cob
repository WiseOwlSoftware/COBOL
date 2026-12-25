      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p3-control
      *> rules: [2002-SR-8.4.5.3-p3, SR-8.4.6.4-p3, 2014-SR-8.4.5.3-p3,
      *>    SR-8.4.6.4-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_5_3-p3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG.
       ENVIRONMENT DIVISION.
             CONFIGURATION SECTION.
             REPOSITORY.
                 INTERFACE IFACE.
             DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-REF USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PROG.
