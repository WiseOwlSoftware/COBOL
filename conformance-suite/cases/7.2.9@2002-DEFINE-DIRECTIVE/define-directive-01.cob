      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2df02_off_defined_condition_redefine
      *> rules: [2002-GR-7.2.9.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.3 GR2 - "Following a DEFINE directive in which the
      *>   OFF phrase is specified, compilation-variable-name-1 shall not
      *>   be used except in a defined condition unless it is redefined
      *>   in a subsequent DEFINE directive." The two uses the rule
      *>   leaves open after OFF are written here and must be ACCEPTED:
      *>   (1) the name in a defined condition, and (2) the name
      *>   redefined by a later DEFINE, then used as a value again.
      *>   A redefinition after OFF needs no OVERRIDE: "the last previous
      *>   DEFINE directive referring to compilation-variable-name-1
      *>   shall have been specified with the OFF phrase" (§2002:7.2.9.2
      *>   SR2) is one of SR2's permitted cases.
      *> EXPECTED OUTPUT, DERIVED:
      *>   BEFORE-OFF-DEFINED  G2V AS 1: "A defined condition using the
      *>                       IS DEFINED syntax evaluates TRUE if
      *>                       compilation-variable-name-1 is currently
      *>                       defined" (§2002:7.2.7.3.3 GR1).
      *>   OFF-NOT-DEFINED     after OFF, G2V IS NOT DEFINED is TRUE
      *>                       (§2002:7.2.7.3.3 GR2); the use is legal.
      *>   OFF-DEFINED-FALSE   after OFF, G2V IS DEFINED is FALSE, so the
      *>                       ELSE text is included.
      *>   REDEFINED-5         G2V redefined AS 5 (no OVERRIDE) and used
      *>                       in a relation: G2V references 5
      *>                       (§2002:7.2.9.3 GR7).
      *>   OVERRIDE-XY         G2W OFF, then redefined with OVERRIDE;
      *>                       G2W = "XY" (§2002:7.2.9.3 GR3).
      *> How each leg can fail: OFF not undefining the name prints an
      *> *-BAD line; refusing a defined condition or a redefinition after
      *> OFF fails the compile. (A use outside a defined condition after
      *> OFF, such as >>IF G2V = 1, is refused at --std 2002, COBOL1619.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DF02.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE G2V AS 1
       >>IF G2V IS DEFINED
           DISPLAY "BEFORE-OFF-DEFINED"
       >>END-IF
       >>DEFINE G2V AS OFF
       >>IF G2V IS NOT DEFINED
           DISPLAY "OFF-NOT-DEFINED"
       >>ELSE
           DISPLAY "OFF-BAD-STILL-DEFINED"
       >>END-IF
       >>IF G2V IS DEFINED
           DISPLAY "OFF-BAD-DEFINED"
       >>ELSE
           DISPLAY "OFF-DEFINED-FALSE"
       >>END-IF
       >>DEFINE G2V AS 5
       >>IF G2V = 5
           DISPLAY "REDEFINED-5"
       >>ELSE
           DISPLAY "REDEFINED-BAD"
       >>END-IF
       >>DEFINE G2W AS "AB"
       >>DEFINE G2W AS OFF
       >>DEFINE G2W AS "XY" OVERRIDE
       >>IF G2W = "XY"
           DISPLAY "OVERRIDE-XY"
       >>END-IF
           GOBACK.
       END PROGRAM G2DF02.
      *>--- test
      *> id: g2df04_parameter_environment
      *> rules: [2002-GR-7.2.9.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.3 GR4 - "If the PARAMETER phrase is specified, the
      *>   value referenced by compilation-variable-name-1 is obtained
      *>   from the operating environment by an implementor-defined
      *>   method when the DEFINE directive is processed. If no value is
      *>   made available from the operating environment,
      *>   compilation-variable-name-1 is not defined."
      *> The implementor-defined method (docs/conformance/7/DOC-A.1-49.md,
      *>   at every edition): the environment variable of the compiler
      *>   process named by the compilation-variable-name in upper case.
      *> EXPECTED OUTPUT, DERIVED:
      *>   PATH-DEFINED            PATH is set in every compiler process
      *>                           (the program search path of the host),
      *>                           so a value is made available and PATH
      *>                           is defined (first sentence;
      *>                           §2002:7.2.7.3.3 GR1).
      *>   UNSET-NOT-DEFINED       no variable G2DF04-NO-SUCH-VAR exists,
      *>                           so the name "is not defined" (second
      *>                           sentence; §2002:7.2.7.3.3 GR2).
      *>   OVERRIDE-NOW-UNDEFINED  G2DF04-WAS-SET AS 1, then AS PARAMETER
      *>                           OVERRIDE with no variable: the value is
      *>                           obtained "when the DEFINE directive is
      *>                           processed", none is available, so the
      *>                           name is not defined from then on.
      *> How each leg can fail: an environment not read prints
      *> PATH-BAD-UNDEFINED; a value invented for an absent variable
      *> prints UNSET-BAD-DEFINED; keeping the earlier definition prints
      *> OVERRIDE-BAD-STILL-DEFINED. Measured: with the variable
      *> G2DF04-NO-SUCH-VAR=3 set, the second line is UNSET-BAD-DEFINED.
      *> The case assumes PATH is in the environment of the compiler and
      *> G2DF04-NO-SUCH-VAR and G2DF04-WAS-SET are not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DF04.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE PATH AS PARAMETER
       >>IF PATH IS DEFINED
           DISPLAY "PATH-DEFINED"
       >>ELSE
           DISPLAY "PATH-BAD-UNDEFINED"
       >>END-IF
       >>DEFINE G2DF04-NO-SUCH-VAR AS PARAMETER
       >>IF G2DF04-NO-SUCH-VAR IS NOT DEFINED
           DISPLAY "UNSET-NOT-DEFINED"
       >>ELSE
           DISPLAY "UNSET-BAD-DEFINED"
       >>END-IF
       >>DEFINE G2DF04-WAS-SET AS 1
       >>DEFINE G2DF04-WAS-SET AS PARAMETER OVERRIDE
       >>IF G2DF04-WAS-SET IS NOT DEFINED
           DISPLAY "OVERRIDE-NOW-UNDEFINED"
       >>ELSE
           DISPLAY "OVERRIDE-BAD-STILL-DEFINED"
       >>END-IF
           GOBACK.
       END PROGRAM G2DF04.
      *>--- test
      *> id: g2df05_single_numeric_literal
      *> rules: [2002-GR-7.2.9.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.3 GR5 - "If the operand of the DEFINE directive
      *>   consists of a single numeric literal, that operand is treated
      *>   as a literal, not as an arithmetic-expression."
      *> Why it is observable: an arithmetic-expression-1 operand is
      *>   evaluated by 7.2.5 (§2002:7.2.9.3 GR6), whose "final result of
      *>   the arithmetic expression shall be truncated to the integer
      *>   part of the value" (§2002:7.2.5.2 GR2); a lone literal is not,
      *>   and the name references the literal (§2002:7.2.9.3 GR7).
      *> EXPECTED OUTPUT, DERIVED:
      *>   LITERAL-1.5           G2V AS 1.5 is a single numeric literal:
      *>                         G2V = 1.5 TRUE, G2V = 1 FALSE.
      *>   EXPRESSION-1          G2W AS 1.5 + 0 is an expression: 1.5,
      *>                         truncated to 1; G2W = 1 TRUE, = 1.5 FALSE.
      *>   SIGNED-LITERAL--2.75  -2.75 is ONE literal ("If a sign is used,
      *>                         it shall appear as the leftmost character
      *>                         of the literal", §2002:8.3.1.2.2.1), so
      *>                         G2Z = -2.75 TRUE, G2Z = -2 FALSE.
      *> How each leg can fail: a lone literal sent down the expression
      *> path prints LITERAL-BAD-TRUNCATED or SIGNED-BAD-TRUNCATED and
      *> drops its own line; an expression left untruncated prints
      *> EXPRESSION-BAD-NOT-TRUNCATED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DF05.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE G2V AS 1.5
       >>IF G2V = 1.5
           DISPLAY "LITERAL-1.5"
       >>END-IF
       >>IF G2V = 1
           DISPLAY "LITERAL-BAD-TRUNCATED"
       >>END-IF
       >>DEFINE G2W AS 1.5 + 0
       >>IF G2W = 1
           DISPLAY "EXPRESSION-1"
       >>END-IF
       >>IF G2W = 1.5
           DISPLAY "EXPRESSION-BAD-NOT-TRUNCATED"
       >>END-IF
       >>DEFINE G2Z AS -2.75
       >>IF G2Z = -2.75
           DISPLAY "SIGNED-LITERAL--2.75"
       >>END-IF
       >>IF G2Z = -2
           DISPLAY "SIGNED-BAD-TRUNCATED"
       >>END-IF
           GOBACK.
       END PROGRAM G2DF05.
      *>--- test
      *> id: g2def02_exponentiation_refused
      *> rules: [2002-SR-7.2.9.2-3]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.2 SR3 with §2002:7.2.5.1 SR1a - "The
      *>   exponentiation operator shall not be specified".
      *>   The DEFINE operand violates the rule; the program is
      *>   refused at --std 2002 (accepted forms: g2def01).
       >>DEFINE X1 AS 2 ** 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DEF02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2def03_division_by_zero_refused
      *> rules: [2002-SR-7.2.9.2-3]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.2 SR3 with §2002:7.2.5.1 SR1c - "a division by
      *>   zero does not occur".
      *>   The DEFINE operand violates the rule; the program is
      *>   refused at --std 2002 (accepted forms: g2def01).
       >>DEFINE X1 AS 4 / (2 - 2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DEF03.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2def04_floating_literal_refused
      *> rules: [2002-SR-7.2.9.2-3]
      *> portable: unverified
      *>---
      *> §2002:7.2.9.2 SR3 with §2002:7.2.5.1 SR1b - "All operands
      *>   shall be fixed-point numeric literals"; 1.0E1 is not.
      *>   The DEFINE operand violates the rule; the program is
      *>   refused at --std 2002 (accepted forms: g2def01).
       >>DEFINE X1 AS 1.0E1 + 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DEF04.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "END"
           STOP RUN.
