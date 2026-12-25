      *>--- conformance-case
      *> id: call_convention_cobol_universal_reference
      *> rules: [2002-GR-8.3.1.1.1-L4.1, 2014-GR-8.3.1.1.1-L4.1,
      *>    GR-8.3.2.2-L4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 (§2002:8.3.1.1.1, §2014:8.3.1.1.1), the
      *> method-name of an INVOKE statement that names no class: "When
      *> the COBOL call convention is implied or COBOL is specified in a
      *> CALL-CONVENTION compiler directive, that method-name is treated
      *> as a COBOL word that maps to the externalized name of the method
      *> to be invoked". The directive specifies COBOL and U is a
      *> universal object reference. A COBOL word is the same in
      *> lowercase and uppercase, so "greet" reaches the method Greet.
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       CLASS-ID. CCUGREET INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "HELLO" TO R.
       END METHOD Greet.
       END OBJECT.
       END CLASS CCUGREET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCUMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CCUGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE CCUGREET.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE CCUGREET "New" RETURNING G
           SET U TO G
           INVOKE U "greet" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM CCUMAIN.
