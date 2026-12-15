*>--- conformance-case
*> id: pb7038-set-object-reference-names-as-written
*> rules: [2002-SR-14.8.35.2-10]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7038 - the SET refusal names the class and the interface as the program wrote them.
*>   cite.py --check "§2002:14.8.35.2 SR10" "an object reference described with an interface-name" -> OK §2002:14.8.35.2
*> P is described with class CႠB, whose objects implement no interface; Q is described with interface IႠB. SR10 b) 2.
*> refuses the SET of P into Q because the objects of CႠB do not implement IႠB. U+10A0 is a letter §2023's case table
*> folds and §2002 Annex D does not (§2002:8.1.2.1 GR4c), so below 2023 the compiler holds the word in a private-use
*> spelling for comparison. The diagnostic names the class and the interface as written: the expected text holds U+10A0.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IႠB.
       END INTERFACE IႠB.
       IDENTIFICATION DIVISION.
       CLASS-ID. CႠB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE.
       END CLASS CႠB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7038SET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CႠB INTERFACE IႠB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE OBJECT REFERENCE CႠB.
       01 Q USAGE OBJECT REFERENCE IႠB.
       PROCEDURE DIVISION.
           SET Q TO P
           STOP RUN.
       END PROGRAM PB7038SET.
