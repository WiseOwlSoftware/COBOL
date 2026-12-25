*>--- conformance-case
*> id: w73d2-pb1460-as-nested-self
*> rules: [SR-8.4.6.3-2, 2014-SR-8.4.5.2-2, 2002-SR-8.4.5.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: w73d2-pb1460-as-nested-self-control
*> source-format: free
*>---
*> §2023:8.4.6.3 SR2, the same in §2002:8.4.5.2 SR2 and
*> §2014:8.4.5.2 SR2: "the program possessing the common attribute
*> and any programs contained within it may reference the
*> program-name only if the program possesses the recursive
*> attribute". W73N2Q is COMMON and not recursive, so its own CALL
*> "W73N2Q" AS NESTED refers to a name that it may not refer to.
*> The call of W73N2, which contains it, is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2.
       PROCEDURE DIVISION.
           CALL "W73N2Q" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2Q IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           CALL "W73N2Q" AS NESTED  *> <<
           GOBACK.
       END PROGRAM W73N2Q.
       END PROGRAM W73N2.
