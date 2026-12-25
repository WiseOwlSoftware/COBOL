*>--- conformance-case
*> id: pb1502-interface-inherits-conflicting-prototypes
*> rules: [SR-11.6.3-5, DOC-A.4.10-2, GR-9.3.10-p1, 2014-SR-11.6.2-5,
*>    2014-GR-9.3.10-p1, 2002-GR-9.3.10-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: pb1502-interface-inherits-conflicting-prototypes-control
*> requires: [A.4.10]
*> source-format: free
*>---
      *> ISO 11.6.3 SR5 (cite.py --check 11.6.3 "If a given method-name is inherited from more than one interface, the
      *> method prototype in each inherited interface shall be such that this interface conforms to all inherited
      *> interfaces" -> OK 11.6.3 5)) and 9.3.10 ("The inheriting interface shall always conform to each of the
      *> inherited interfaces"): N5C inherits SPEAK from N5A (one formal) and from N5B (none), and one method SPEAK
      *> cannot conform to both (9.3.8.2.3 rule 1: the same number of formal parameters).  Before PB1502 the
      *> violation surfaced only when a class IMPLEMENTS N5C; N5C itself, implemented by nothing, was accepted.
      *> COBOL2762 on the inheriting interface.  kb/Work PB1502.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5A.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE N5A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5B.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5B.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5C INHERITS FROM N5A N5B. *> <<
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5A
           INTERFACE N5B.
       END INTERFACE N5C.
