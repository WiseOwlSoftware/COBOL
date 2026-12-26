      *>--- conformance-case
      *> id: repository_of_a_function_prototype_and_definition
      *> rules: [GR-8.13-p2, 2002-GR-8.13-p3, 2014-GR-8.13-p2,
      *>    2002-GR-12.2.7.3-11, 2014-GR-12.3.7.3-11,
      *>    2002-SR-12.2.7.2-10, 2014-SR-12.3.7.2-10, SR-12.3.8.3-10,
      *>    GR-12.3.8.4-11, 2002-GR-10.5.3-1, 2014-GR-10.6.3-1,
      *>    GR-10.6.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> files: [C8BRGPT.cbl, C8BRGD.cbl, C8BRGC.cbl, C8BRGP.cbl]
      *> compilations: ["C8BRGPT.cbl update", "C8BRGD.cbl update",
      *>    C8BRGC.cbl, C8BRGP.cbl, "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p2: "Whether the information is taken from a
      *> prototype or a definition, the information stored in the
      *> external repository about the signature of a program or a
      *> function is the same."
      *> The compilations are: the prototype of the function C8BRGP
      *> and the definition of the function C8BRGD, each with the
      *> update asked for; the caller C8BRGC, whose group has neither,
      *> so it takes the details of both from the repository; the
      *> definition of C8BRGP; and this program, which starts the
      *> caller. Both functions have the same signature, and each
      *> gives its second argument, the double of the first as four
      *> characters, 21 * 2 = 42, and a space, for its returning item
      *> has eight characters.
      *> Fails if a function prototype puts nothing in the repository,
      *> or something else than a definition does: the caller is
      *> refused, or the line of C8BRGP is not that of C8BRGD.
      *> repository_signature_of_prototype_and_definition shows the
      *> same of a program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRGM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8BRGC"
           STOP RUN.
       END PROGRAM C8BRGM.
