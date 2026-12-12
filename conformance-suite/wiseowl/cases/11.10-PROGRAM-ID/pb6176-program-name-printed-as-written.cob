*>--- conformance-case
*> id: pb6176-program-name-printed-as-written
*> rules: [SR-11.10.3-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB6176 - a diagnostic about a program names the program as the program wrote it.
*>   cite.py --check "§2023:11.10.3 SR4" "The COMMON clause may be specified only if the program is contained within
*>     another program" -> OK §2023:11.10.3 SR4
*> PႠG is an outermost program whose PROGRAM-ID writes COMMON, so SR4 refuses it (COBOL0887). U+10A0 is a letter
*> 2023's case table folds and 2002's does not, so below 2023 the compiler holds the word in a private-use spelling for
*> comparison (the sibling case pb6176-redefines-and-own-name-printed-as-written). The diagnostic names the program as
*> written: the expected text holds U+10A0, never the stand-in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PႠG COMMON.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PႠG.
