      *>--- conformance-case
      *> id: repository_signature_of_prototype_and_definition
      *> rules: [GR-8.13-p1, GR-8.13-p2, 2002-GR-8.13-p1,
      *>    2002-GR-8.13-p2, 2002-GR-8.13-p3, 2014-GR-8.13-p1,
      *>    2014-GR-8.13-p2, 2002-GR-10.5.3-1, 2014-GR-10.6.3-1,
      *>    2002-SR-12.2.7.2-14, 2014-SR-12.3.7.2-14, SR-12.3.8.3-14,
      *>    2002-GR-12.2.7.3-10, 2014-GR-12.3.7.3-10, GR-12.3.8.4-10,
      *>    GR-10.6.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> files: [C8BRPPT.cbl, C8BRPD.cbl, C8BRPC.cbl, C8BRPP.cbl]
      *> compilations: ["C8BRPPT.cbl update", "C8BRPD.cbl update",
      *>    C8BRPC.cbl, C8BRPP.cbl, "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository "contains all
      *> information required for activating programs, functions, or
      *> methods", among it the parameters, "the manner of receiving
      *> parameters (by reference or by value) and whether they are
      *> optional or not", and the returning item. p2: "Whether the
      *> information is taken from a prototype or a definition, the
      *> information stored in the external repository about the
      *> signature of a program or a function is the same." The
      *> compilations are: the prototype of C8BRPP and the definition of
      *> C8BRPD, each with the update asked for; the caller C8BRPC,
      *> whose group has neither, so it takes the details of both from
      *> the repository (§2023:12.3.8.4 GR10c); the definition of
      *> C8BRPP; and this program, which starts the caller. Both
      *> programs have the same signature and the same statements. The
      *> CALL names the program alone, so what it does with the
      *> arguments comes from the signature: the first is passed by
      *> reference (its new value is seen), the second may be OMITTED,
      *> the third is passed by value (its new value is not seen, and an
      *> expression is allowed), and the result is returned. 5 + 1 + 7 +
      *> 1 = 14, then 6 + 1 + 5 + 1 = 13.
      *> Fails if a part of the signature is not in the repository (the
      *> CALL is refused, or the third argument is passed by reference),
      *> or if the four lines for C8BRPD, known by its definition, are
      *> not those for C8BRPP, known by its prototype.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRPM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8BRPC"
           STOP RUN.
       END PROGRAM C8BRPM.
