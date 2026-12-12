      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4958-factory-paragraph-with-an-item-named-factory
      *> rules: [FMT-11.4.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4958 - at COBOL-85, where 8.9 leaves FACTORY free, a data item named
      *> FACTORY is a user-defined word, and the class definition whose FACTORY paragraph
      *> (§2023:11.4) holds it, a COBOL-2002 construct, draws the same named edition refusal
      *> COBOL0900 as without the item. The reservation gate retypes the declared free word
      *> to a user-defined word; at the paragraph header that reading fails, so the gate
      *> gives the header back its keyword. Fails if the header draws COBOL5506
      *> "unexpected 'FACTORY'".
       IDENTIFICATION DIVISION.
       CLASS-ID. PB4958F.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FACTORY PIC X.
       END FACTORY.
       END CLASS PB4958F.
      *>--- test
      *> id: l1c09-factory-implements-not-in-class-repository
      *> rules: [SR-11.4.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:11.4.3 SR1 — the FACTORY paragraph's IMPLEMENTS names an
      *> interface that is not in the class definition's REPOSITORY.
      *> Rule: "Interface-name-1 shall be the name of an interface
      *> specified in the REPOSITORY paragraph of the containing class
      *> definition."
      *> cite.py: OK  §2023:11.4.3 SR1  (Syntax rules)
      *> L1C09I is a real interface of the compilation group and is
      *> declared in the PROGRAM's REPOSITORY, and the factory defines
      *> a conforming SPEAK, so the only defect is that the class
      *> L1C09K's own REPOSITORY paragraph does not specify L1C09I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09K
           INTERFACE L1C09I.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C09K "SPEAK".
           STOP RUN.
       END PROGRAM L1C09P.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C09I.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09K.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C09I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY SPEAKS".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS L1C09K.
      *>--- test
      *> id: l1c09-factory-implements-nonconforming-method
      *> rules: [SR-11.4.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:11.4.3 SR2 — the factory's method for an implemented
      *> interface's prototype does not conform to it.
      *> Rule: "Each method prototype in each implemented interface
      *> shall be such that the factory interface of this class
      *> conforms to all implemented interfaces."
      *> cite.py: OK  §2023:11.4.3 SR2  (Syntax rules)
      *> The prototype SPEAK of L1C09O takes a PIC 9(4) parameter; the
      *> factory's SPEAK takes PIC 9(8). Interface conformance
      *> (§2023:9.3.8.2.3) requires the formal parameters to match, so the
      *> factory interface does not conform to L1C09O. SR1 is
      *> satisfied (L1C09O is in the class REPOSITORY).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C09W "SPEAK" USING N.
           STOP RUN.
       END PROGRAM L1C09R.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09O.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       END INTERFACE L1C09O.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C09O.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C09O.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(8).
       PROCEDURE DIVISION USING P.
           DISPLAY P.
       END METHOD SPEAK.
       END FACTORY.
       END CLASS L1C09W.
