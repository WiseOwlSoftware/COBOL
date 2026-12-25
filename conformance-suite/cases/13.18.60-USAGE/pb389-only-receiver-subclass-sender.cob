      *>--- conformance-case
      *> id: pb389-only-receiver-subclass-sender
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12,
      *>    2014-SR-14.9.35.2-12, 2014-GR-13.18.60.3-21,
      *>    2002-SR-14.8.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the violation is in the words the source writes"}
      *> control: pb389-only-receiver-subclass-sender-control
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.39.3 syntax rule 12 a)1.: "if the data item referenced by identifier-3 is
      *> described with an ONLY phrase, the data item referenced by identifier-4 shall be
      *> described with the ONLY phrase, and the object-class-name specified in the
      *> description of the data item referenced by identifier-4 shall be the same as the
      *> object-class-name specified in the description of the data item referenced by
      *> identifier-3."  §2023:13.18.60.4 GR22d.2.b. is the reason: an ONLY reference "shall
      *> contain … an instance object of the specified class", never a subclass instance —
      *> so the SUBCLASS assignment a)2. permits without ONLY is exactly what a)1. forbids
      *> with it.  The permitted twin (the same SET without ONLY) runs in
      *> conformance-suite/cases/14.9.39-SET/l1_set_sr12a2_class_conformance.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B
           CLASS PB389N4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO USAGE OBJECT REFERENCE PB389N4B ONLY.
       01 D  USAGE OBJECT REFERENCE PB389N4D.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N4D "NEW" RETURNING D.
<<         SET BO TO D.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB389N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4D INHERITS FROM PB389N4B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4D.
