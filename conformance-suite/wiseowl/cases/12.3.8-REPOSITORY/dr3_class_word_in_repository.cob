      *>--- conformance-case
      *> id: dr3_class_word_in_repository
      *> rules: [SR-12.3.8.3-6, SR-12.3.8.3-9, GR-12.3.8.4-6,
      *>    GR-12.3.8.4-9, DOC-A.1-161, DOC-A.1-162,
      *>    DOC-A.1-163, 2014-SR-12.3.7.2-6,
      *>    2014-SR-12.3.7.2-9, 2014-GR-12.3.7.3-6,
      *>    2014-GR-12.3.7.3-9, 2002-SR-12.2.7.2-6,
      *>    2002-SR-12.2.7.2-9, 2002-GR-12.2.7.3-6,
      *>    2002-GR-12.2.7.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> files: [dr3_class_lib.cbl]
      *> build: ["dr3_class_lib.cbl > D3CLIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. CLASS and INTERFACE specifiers without AS
      *> name a class, an interface and a parameterized class of
      *> the external repository that are declared with AS, by
      *> their words alone. §2023:12.3.8.3 SR6 and SR9
      *> (§2014:12.3.7.2, §2002:12.2.7.2) ask for information "in
      *> the external repository for the class class-name-1" and
      *> for the interface, which the library holds. GR6 and GR9
      *> leave it to the implementor how the specifier and the
      *> repository determine which one is used: determination
      *> D-R3 (docs/conformance/3/D-R3.md), the externalized name
      *> first and then the declared word.
      *>
      *> DERIVATION.
      *>
      *>   FACTORY  INVOKE D3CCW runs the factory method of the
      *>            library's class D3CCW AS "D3CCX".
      *>   SPOKEN   the class implements D3CIW AS "D3CIX", so a
      *>            reference typed D3CIW holds its object.
      *>   PARAM    D3CEW expands D3CPW AS "D3CPX". D3CQW names the
      *>            same definition, which the library holds, so it
      *>            is legal although nothing expands it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3CCW
           INTERFACE D3CIW
           CLASS D3CPW
           CLASS D3CQW AS "D3CPX"
           CLASS D3CEW EXPANDS D3CPW USING D3CCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE D3CCW.
       01 T USAGE OBJECT REFERENCE D3CIW.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D3CCW "SAY"
           INVOKE D3CCW "NEW" RETURNING O
           SET T TO O
           INVOKE T "SPEAK"
           INVOKE D3CEW "SAY"
           STOP RUN.
       END PROGRAM D3CM.
