      *>--- conformance-case
      *> id: pb7270_base_named_by_a_program
      *> rules: [GR-16.2.1.2-1, GR-16.2.2.2-1, GR-16.1-p1,
      *>    GR-16.2.1.1-p1, GR-16.2.2.1-p1, 2014-FMT-13.18.60.1,
      *>    2014-GR-16.2.1-p1, 2014-GR-16.2.2-p1, 2014-GR-16.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:16.1: "A standard class BASE shall be provided by the
      *>   implementation." A program that names it in its REPOSITORY
      *>   paragraph and defines no class of its own uses it directly.
      *> §2023:16.2.1.2 GR1: "The New method allocates storage for an
      *>   object ... and returns a reference to the created object."
      *> §2023:16.2.2.2 GR1: "When invoked on an instance object, the
      *>   FactoryObject method determines the class of the object and
      *>   returns a reference to the factory object associated with
      *>   that class."
      *> OB and OB2 receive New's object (OBJECT REFERENCE BASE, and
      *>   BASE ONLY); OF-B and OF-U the factory object of BASE, by SET
      *>   (§2023:14.9.39 Format 5) and by FactoryObject on OB's object,
      *>   whose class is BASE, so the two are the same object: SAME
      *>   FACTORY. New invoked on that factory object sets OR-U, and
      *>   the object view OR-U AS BASE puts it back in OB: NOT NULL.
      *>   Fails if a reference to the standard class is typed by a
      *>   class the program does not define (the compile is refused or
      *>   crashes), or if FactoryObject names another factory.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70BP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR-U USAGE OBJECT REFERENCE.
       01 OB USAGE OBJECT REFERENCE BASE.
       01 OB2 USAGE OBJECT REFERENCE BASE ONLY.
       01 OF-B USAGE OBJECT REFERENCE FACTORY OF BASE.
       01 OF-U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE BASE "NEW" RETURNING OB
           INVOKE BASE "NEW" RETURNING OB2
           SET OF-U TO BASE
           INVOKE OB "FactoryObject" RETURNING OF-B
           IF OF-B = OF-U
               DISPLAY "SAME FACTORY"
           ELSE
               DISPLAY "OTHER FACTORY"
           END-IF
           SET OB TO NULL
           INVOKE OF-B "NEW" RETURNING OR-U
           SET OB TO OR-U AS BASE
           IF OB = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
