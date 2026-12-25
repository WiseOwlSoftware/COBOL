*>--- conformance-case
*> id: g2002-object-lacks-interface-method
*> rules: [SR-11.8.3-2, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2,
*>    2014-GR-9.3.8.1.2-p1, GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1,
*>    2002-GR-9.3.7.1.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the violation stands in the source text of the paragraph"}
*> control: g2002-object-lacks-interface-method-control
*> source-format: free
*>---
*> §2023:11.8.3 SR2 - "shall be such that the object interface of this class conforms to all
*> implemented interfaces": the interface has a method prototype M and the object has no method of
*> that name, so its interface does not conform. A method that does not agree with the prototype
*> would break the METHOD-ID rule on an implemented method too.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBVN7B.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
       END METHOD M.
       END INTERFACE IBVN7B.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN7B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBVN7B.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBVN7B. *> <<
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CBVN7B.
IDENTIFICATION DIVISION.
PROGRAM-ID. CBVN7MB.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM CBVN7MB.
