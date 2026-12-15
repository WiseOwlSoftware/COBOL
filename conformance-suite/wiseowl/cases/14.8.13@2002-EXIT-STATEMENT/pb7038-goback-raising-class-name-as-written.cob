*>--- conformance-case
*> id: pb7038-goback-raising-class-name-as-written
*> rules: [2002-SR-14.8.13.2-5]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7038 - the RAISING refusal names the class of the raised object reference as the program wrote it.
*>   cite.py --check "§2002:14.8.13.2 SR5" "the class identified by that class-name or one of the superclasses of that class is specified in the RAISING phrase" -> OK
*> Method M of class CႠR raises R, described with CႠR, but its procedure division header specifies no RAISING phrase, so
*> SR5 a) refuses it (GOBACK follows EXIT's rule, §2002:14.8.17.3 GR1). U+10A0 is a letter §2023's case table folds and
*> §2002 Annex D does not (§2002:8.1.2.1 GR4c), so below 2023 the compiler holds the word in a private-use spelling for
*> comparison. The diagnostic names the class as written: the expected text holds U+10A0.
       IDENTIFICATION DIVISION.
       CLASS-ID. CႠR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS CႠR.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE CႠR.
       PROCEDURE DIVISION.
           GOBACK RAISING R.
       END METHOD M.
       END OBJECT.
       END CLASS CႠR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7038GB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7038GB.
