- **D-2002-GOBACK-RAISING — at COBOL-2002 the RAISING phrase of GOBACK answers to the syntax rules of the EXIT statement it operates as**. §2002:14.8.17.2 states one
  syntax rule, about declaratives with GLOBAL, and none about the phrase. §2002:14.8.17.3 gives the phrase its whole meaning by equivalence: a GOBACK in a program under the control of a calling
  runtime element "operates as if executing an EXIT PROGRAM statement with the RAISING phrase, if any, that is specified in the GOBACK statement" (GR1), one in a function as an EXIT FUNCTION
  statement (GR3) and one in a method as an EXIT METHOD statement (GR4). An EXIT statement whose phrase breaks §2002:14.8.13.2 SR3 (a level-3 exception-name, and an EC-USER name that the
  procedure division header's RAISING phrase holds), SR5 (an object reference of a class or interface the header names, never a universal one) or SR6 (LAST only in a declarative procedure)
  cannot be written, so a GOBACK with that phrase has no defined execution. Wise Owl COBOL refuses it at compile time, at `--std 2002` as the later editions do by rules of GOBACK's own
  (§2014:14.9.17.2 SR2 to SR5, §2023:14.9.18.3 SR2 to SR5), and the message cites the EXIT rule and the general rule that brings it in. In a main program GR2 ignores the phrase at run time; the
  phrase is checked all the same, because the same program may be called. <!-- maintainers: Witness: `conformance:cases/14.8.17@2002-GOBACK-STATEMENT/goback-in-function-raising-universal-reference`. -->
