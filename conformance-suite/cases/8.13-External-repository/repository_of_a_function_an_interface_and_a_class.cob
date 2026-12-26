      *>--- conformance-case
      *> id: repository_of_a_function_an_interface_and_a_class
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p1, 2002-GR-8.13-p2,
      *>    2014-GR-8.13-p1, 2002-GR-10.1-p4, 2014-GR-10.2-p4,
      *>    GR-10.2-p4]
      *> accept: {from: 2002}
      *> files: [C8BRFN.cbl, C8BRIF.cbl, C8BRCL.cbl]
      *> compilations: ["C8BRFN.cbl update", "C8BRIF.cbl update",
      *>    "C8BRCL.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository "contains all
      *> information required for activating programs, functions, or
      *> methods and for checking conformance", among it the type of the
      *> source unit, "the object properties of the source unit, if any"
      *> and "the methods contained in the source unit, if any, and
      *> details about the method's externalized name, parameters,
      *> returning item, and entry convention". A function, an interface
      *> and a class that implements it are compiled apart, each with
      *> the update asked for. The class takes the interface from the
      *> repository, and this program takes all three. It activates the
      *> function (21 * 2 = 42); invokes the method through the
      *> interface (0 + 42 = 42, and the argument, passed by reference,
      *> becomes 43); sets the property to 7 and invokes the method
      *> again (7 + 43 = 50); and shows the property. The method-name is
      *> ADDTO and its externalized name ADD-TO, by which it is invoked:
      *> literal-1, "if specified, is the name of method that is
      *> externalized to the operating environment" (§2023:11.7.4 GR1 b).
      *> Fails if one of these facts is not in the repository: the unit
      *> that needs it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C8BRFN
           INTERFACE C8BRIF
           CLASS C8BRCL
           PROPERTY TOTAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE C8BRCL.
       01  I USAGE OBJECT REFERENCE C8BRIF.
       01  N PIC 9(4) VALUE 21.
       01  R PIC 9(4).
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C8BRFN(N) TO N
           MOVE N TO E
           DISPLAY E
           INVOKE C8BRCL "NEW" RETURNING O
           SET I TO O
           INVOKE I "ADD-TO" USING N RETURNING R
           PERFORM SHOW-P
           MOVE 7 TO TOTAL OF O
           INVOKE I "ADD-TO" USING N RETURNING R
           PERFORM SHOW-P
           MOVE TOTAL OF O TO E
           DISPLAY E
           STOP RUN.
       SHOW-P.
           MOVE R TO E
           DISPLAY E
           MOVE N TO E
           DISPLAY E.
       END PROGRAM C8BRFM.
