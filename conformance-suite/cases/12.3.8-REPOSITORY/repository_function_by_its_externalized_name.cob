      *>--- conformance-case
      *> id: repository_function_by_its_externalized_name
      *> rules: [GR-12.3.8.4-11, 2014-GR-12.3.7.3-11,
      *>    2002-GR-12.2.7.3-11]
      *> accept: {from: 2002}
      *> files: [C8BREXF.cbl]
      *> compilations: ["C8BREXF.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR11 c) (§2014:12.3.7.3 GR11, §2002:12.2.7.3
      *> GR11): "the details are taken from the external repository
      *> for the function with the same name as the externalized name
      *> of the function prototype. That function is the one that will
      *> be activated."
      *> The function C8BREXF, compiled first with the update asked
      *> for, has the externalized name C8BREXL and gives the double of
      *> its argument. The specifier here is FUNCTION FF AS "C8BREXL",
      *> and this compilation group has no function, so FF (21) is the
      *> 42 of that function.
      *> Fails if the repository is searched for FF: nothing is known
      *> of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREXM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FF AS "C8BREXL".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 21.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FF (N) TO E
           DISPLAY "[" E "]"
           STOP RUN.
       END PROGRAM C8BREXM.
