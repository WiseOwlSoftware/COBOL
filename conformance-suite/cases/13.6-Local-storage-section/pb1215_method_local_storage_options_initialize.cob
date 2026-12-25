*>--- conformance-case
*> id: pb1215_method_local_storage_options_initialize
*> rules: [GR-13.6.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> Each item is compared with the hexadecimal literal of the fill, since the character
*> X"41" stands for is the coded character set's.
*> M2 has no OPTIONS paragraph, so the content of an item without a VALUE clause would
*> be undefined there (§2023:13.18.63.4 GR4): its item has a VALUE clause.
      *> PB1215 - ISO 13.6.4 GR2 sends LOCAL-STORAGE to 11.9.10, whose
      *>   GR2 applies the OPTIONS INITIALIZE clause of the source element
      *>   to the storage allocated for the sections it names; 11.9.4 GR1
      *>   carries a class-level clause into the methods it contains
      *>   unless a method's own OPTIONS paragraph overrides it.
      *> cite.py --check 13.6.4 "Data items in the local-storage section
      *>   are initialized as indicated in 11.9.10" -> OK  13.6.4 2)
      *> Derivation (VALUE-less PIC X(3) LOCAL-STORAGE items):
      *>   LSICLS.M1 has its own INITIALIZE LOCAL-STORAGE TO X"41": every
      *>     activation starts with three X"41" (invoked twice).
      *>   LSICLS.M2 has none and the class has none: no background, so the
      *>     alphanumeric item is spaces (no fill leaks between methods).
      *>   LSJCLS carries INITIALIZE LOCAL-STORAGE TO X"42" at class level:
      *>     its method M1 inherits it. Its method M3 has its own
      *>     clause TO X"43", which overrides.
       IDENTIFICATION DIVISION.
       CLASS-ID. LSICLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"41".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           IF F = ALL X"41" DISPLAY "M1 FILLED"
           ELSE DISPLAY "M1 NOT FILLED" END-IF.
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3) VALUE "VVV".
       PROCEDURE DIVISION.
           DISPLAY "G=[" F "]".
       END METHOD M2.
       END OBJECT.
       END CLASS LSICLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. LSJCLS INHERITS FROM BASE.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"42".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           IF F = ALL X"42" DISPLAY "INHERITED FILLED"
           ELSE DISPLAY "INHERITED NOT FILLED" END-IF.
       END METHOD M1.
       METHOD-ID. M3.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"43".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION.
           IF F = ALL X"43" DISPLAY "OVERRIDDEN FILLED"
           ELSE DISPLAY "OVERRIDDEN NOT FILLED" END-IF.
       END METHOD M3.
       END OBJECT.
       END CLASS LSJCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1215.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LSICLS
           CLASS LSJCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE LSICLS.
       01 O2 USAGE OBJECT REFERENCE LSJCLS.
       PROCEDURE DIVISION.
           INVOKE LSICLS "NEW" RETURNING O1
           INVOKE O1 "M1"
           INVOKE O1 "M1"
           INVOKE O1 "M2"
           INVOKE LSJCLS "NEW" RETURNING O2
           INVOKE O2 "M1"
           INVOKE O2 "M3"
           STOP RUN.
