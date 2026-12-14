*>--- conformance-case
*> id: pb7021-returning-circularity-names-as-written
*> rules: [2002-GR-9.3.7.1.2-5]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7021 - the returning-circularity refusal names both interfaces as the program wrote them.
*>   cite.py --check "§2002:9.3.7.1.2 GR5" "shall not directly or indirectly reference interface-1" -> OK §2002:9.3.7.1.2
*> Class CႠCIRC implements IႠCIRC, and method M of each returns an object reference described with CႠCIRC: the class's
*> returning item references IႠCIRC through CႠCIRC, and the interface's references the class's own interface, so GR5's
*> last paragraph refuses the pair. U+10A0 is a letter §2023's case table folds and §2002 Annex D does not
*> (§2002:8.1.2.1 GR4c), so below 2023 the compiler holds the word in a private-use spelling for comparison. The
*> diagnostic names the interface and the class as written: the expected text holds U+10A0.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IႠCIRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CႠCIRC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE CႠCIRC.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M.
       END INTERFACE IႠCIRC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CႠCIRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS CႠCIRC INTERFACE IႠCIRC.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IႠCIRC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE CႠCIRC.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS CႠCIRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7021RC.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7021RC.
